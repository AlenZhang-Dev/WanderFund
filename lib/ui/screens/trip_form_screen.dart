import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../core/constants.dart';
import '../../core/validators.dart';
import '../../data/models/trip.dart';
import '../../logic/trip_controller.dart';

class TripFormScreen extends GetView<TripController> {
  const TripFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Trip? existingTrip = Get.arguments as Trip?;
    final isEditing = existingTrip != null;

    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController(text: existingTrip?.title);
    final notesController = TextEditingController(text: existingTrip?.notes);
    
    final RxString selectedStatus =
        (existingTrip?.status.name ?? 'wishlist').obs;
    final RxString selectedPriority =
        (existingTrip?.priority.name ?? 'medium').obs;
    final Rx<DateTime?> startDate = Rx(existingTrip?.startDate);
    final Rx<DateTime?> endDate = Rx(existingTrip?.endDate);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Trip' : 'New Trip'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Title
            TextFormField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Trip Title',
                hintText: 'e.g., Tokyo Cherry Blossom Tour',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.title),
              ),
              validator: (value) => Validators.validateRequired(
                value,
                fieldName: 'Title',
              ),
            ),
            const SizedBox(height: 16),

            // Status
            Obx(() => DropdownButtonFormField<String>(
                  value: selectedStatus.value,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.flag),
                  ),
                  items: TripStatus.values
                      .map((status) => DropdownMenuItem(
                            value: status.name,
                            child: Text(status.name.toUpperCase()),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) selectedStatus.value = value;
                  },
                )),
            const SizedBox(height: 16),

            // Priority
            Obx(() => DropdownButtonFormField<String>(
                  value: selectedPriority.value,
                  decoration: const InputDecoration(
                    labelText: 'Priority',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.priority_high),
                  ),
                  items: Priority.values
                      .map((priority) => DropdownMenuItem(
                            value: priority.name,
                            child: Row(
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: AppConstants
                                        .priorityColors[priority.name],
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(priority.name.toUpperCase()),
                              ],
                            ),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) selectedPriority.value = value;
                  },
                )),
            const SizedBox(height: 16),

            // Start Date
            Obx(() => _buildDatePicker(
                  context: context,
                  label: 'Start Date',
                  date: startDate.value,
                  onSelectDate: (date) => startDate.value = date,
                  validator: () => Validators.validateDatesForStatus(
                    selectedStatus.value,
                    startDate.value,
                    endDate.value,
                  ),
                )),
            const SizedBox(height: 16),

            // End Date
            Obx(() => _buildDatePicker(
                  context: context,
                  label: 'End Date',
                  date: endDate.value,
                  onSelectDate: (date) => endDate.value = date,
                  validator: () {
                    final statusError = Validators.validateDatesForStatus(
                      selectedStatus.value,
                      startDate.value,
                      endDate.value,
                    );
                    if (statusError != null) return statusError;
                    
                    return Validators.validateDateRange(
                      startDate.value,
                      endDate.value,
                    );
                  },
                )),
            const SizedBox(height: 16),

            // Notes
            TextFormField(
              controller: notesController,
              decoration: const InputDecoration(
                labelText: 'Notes',
                hintText: 'Add any additional details',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.note),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),

            // Save Button
            ElevatedButton(
              onPressed: () => _saveTrip(
                context,
                formKey,
                isEditing,
                existingTrip,
                titleController,
                notesController,
                selectedStatus.value,
                selectedPriority.value,
                startDate.value,
                endDate.value,
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(isEditing ? 'Update Trip' : 'Create Trip'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDatePicker({
    required BuildContext context,
    required String label,
    required DateTime? date,
    required Function(DateTime) onSelectDate,
    required String? Function() validator,
  }) {
    final dateFormat = DateFormat(AppConstants.dateFormat);

    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        );
        if (picked != null) {
          onSelectDate(picked);
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          prefixIcon: const Icon(Icons.calendar_today),
          errorText: validator(),
        ),
        child: Text(
          date != null ? dateFormat.format(date) : 'Select date',
          style: TextStyle(
            color: date != null ? null : Colors.grey,
          ),
        ),
      ),
    );
  }

  Future<void> _saveTrip(
    BuildContext context,
    GlobalKey<FormState> formKey,
    bool isEditing,
    Trip? existingTrip,
    TextEditingController titleController,
    TextEditingController notesController,
    String selectedStatus,
    String selectedPriority,
    DateTime? startDate,
    DateTime? endDate,
  ) async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    final trip = Trip(
      id: existingTrip?.id,
      title: titleController.text.trim(),
      status: TripStatus.values.firstWhere((s) => s.name == selectedStatus),
      priority: Priority.values.firstWhere((p) => p.name == selectedPriority),
      startDate: startDate,
      endDate: endDate,
      notes: notesController.text.trim().isEmpty
          ? null
          : notesController.text.trim(),
      createdAt: existingTrip?.createdAt,
    );

    final success = isEditing
        ? await controller.updateTrip(trip)
        : await controller.addTrip(trip);

    if (success && context.mounted) {
      Get.back();
      Get.snackbar(
        'Success',
        isEditing ? 'Trip updated' : 'Trip created',
        snackPosition: SnackPosition.BOTTOM,
      );
    } else if (context.mounted) {
      Get.snackbar(
        'Error',
        controller.errorMessage.isNotEmpty
            ? controller.errorMessage
            : 'Failed to save trip',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red[100],
      );
    }
  }
}
