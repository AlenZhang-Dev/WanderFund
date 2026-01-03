import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants.dart';
import '../../core/validators.dart';
import '../../data/models/trip.dart';
import '../../data/models/expense.dart';
import '../../logic/trip_detail_controller.dart';

class ExpenseFormScreen extends StatelessWidget {
  const ExpenseFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments as Map<String, dynamic>;
    final Trip trip = args['trip'] as Trip;
    final Expense? existingExpense = args['expense'] as Expense?;
    final isEditing = existingExpense != null;

    final formKey = GlobalKey<FormState>();
    final itemNameController =
        TextEditingController(text: existingExpense?.itemName);
    final estimatedCostController = TextEditingController(
      text: existingExpense?.estimatedCost.toString(),
    );
    final actualCostController = TextEditingController(
      text: existingExpense?.actualCost?.toString(),
    );

    final RxString selectedCategory =
        (existingExpense?.category.name ?? 'flight').obs;
    final RxBool isPaid = (existingExpense?.isPaid ?? false).obs;

    final controller = Get.find<TripDetailController>(tag: 'trip_${trip.id}');

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Expense' : 'New Expense'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Item Name
            TextFormField(
              controller: itemNameController,
              decoration: const InputDecoration(
                labelText: 'Item Name',
                hintText: 'e.g., Round-trip flights',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.label),
              ),
              validator: (value) => Validators.validateRequired(
                value,
                fieldName: 'Item name',
              ),
            ),
            const SizedBox(height: 16),

            // Category
            Obx(() => DropdownButtonFormField<String>(
                  value: selectedCategory.value,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.category),
                  ),
                  items: ExpenseCategory.values
                      .map((category) => DropdownMenuItem(
                            value: category.name,
                            child: Row(
                              children: [
                                Icon(
                                  AppConstants.categoryIcons[category.name],
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(category.name.toUpperCase()),
                              ],
                            ),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) selectedCategory.value = value;
                  },
                )),
            const SizedBox(height: 16),

            // Estimated Cost
            TextFormField(
              controller: estimatedCostController,
              decoration: InputDecoration(
                labelText: 'Estimated Cost',
                hintText: '0',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.attach_money),
                prefixText: AppConstants.currencySymbol,
              ),
              keyboardType: TextInputType.number,
              validator: (value) => Validators.validatePositiveNumber(
                value,
                fieldName: 'Estimated cost',
              ),
            ),
            const SizedBox(height: 16),

            // Is Paid Checkbox
            Obx(() => CheckboxListTile(
                  title: const Text('Mark as Paid'),
                  subtitle: const Text(
                    'Check this if you have already paid for this item',
                  ),
                  value: isPaid.value,
                  onChanged: (value) => isPaid.value = value ?? false,
                  secondary: const Icon(Icons.payment),
                )),
            const SizedBox(height: 16),

            // Actual Cost (only shown if isPaid is true)
            Obx(() => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: isPaid.value ? null : 0,
                  child: isPaid.value
                      ? Column(
                          children: [
                            TextFormField(
                              controller: actualCostController,
                              decoration: InputDecoration(
                                labelText: 'Actual Cost',
                                hintText: 'Leave empty to use estimated cost',
                                border: const OutlineInputBorder(),
                                prefixIcon: const Icon(Icons.money),
                                prefixText: AppConstants.currencySymbol,
                                helperText:
                                    'Enter the actual amount you paid',
                              ),
                              keyboardType: TextInputType.number,
                              validator: (value) =>
                                  Validators.validateCurrency(
                                value,
                                fieldName: 'Actual cost',
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                        )
                      : const SizedBox.shrink(),
                )),

            // Warning if actual > estimated
            Obx(() {
              if (!isPaid.value) return const SizedBox.shrink();
              
              final estimated =
                  double.tryParse(estimatedCostController.text) ?? 0;
              final actual =
                  double.tryParse(actualCostController.text) ?? estimated;

              if (actual > estimated) {
                return Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    border: Border.all(color: Colors.red),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning, color: Colors.red),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Actual cost exceeds estimated by ${AppConstants.currencySymbol}${(actual - estimated).toStringAsFixed(0)}',
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );
              }
              return const SizedBox.shrink();
            }),

            // Save Button
            ElevatedButton(
              onPressed: () => _saveExpense(
                context,
                formKey,
                isEditing,
                existingExpense,
                trip,
                controller,
                itemNameController,
                estimatedCostController,
                actualCostController,
                selectedCategory.value,
                isPaid.value,
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(isEditing ? 'Update Expense' : 'Add Expense'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveExpense(
    BuildContext context,
    GlobalKey<FormState> formKey,
    bool isEditing,
    Expense? existingExpense,
    Trip trip,
    TripDetailController controller,
    TextEditingController itemNameController,
    TextEditingController estimatedCostController,
    TextEditingController actualCostController,
    String selectedCategory,
    bool isPaid,
  ) async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    final estimated = double.parse(estimatedCostController.text);
    final actual = actualCostController.text.isEmpty
        ? null
        : double.parse(actualCostController.text);

    final expense = Expense(
      id: existingExpense?.id,
      tripId: trip.id,
      itemName: itemNameController.text.trim(),
      category: ExpenseCategory.values
          .firstWhere((c) => c.name == selectedCategory),
      estimatedCost: estimated,
      actualCost: actual,
      isPaid: isPaid,
      createdAt: existingExpense?.createdAt,
    );

    final success = isEditing
        ? await controller.updateExpense(expense)
        : await controller.addExpense(expense);

    if (success && context.mounted) {
      Get.back();
      Get.snackbar(
        'Success',
        isEditing ? 'Expense updated' : 'Expense added',
        snackPosition: SnackPosition.BOTTOM,
      );
    } else if (context.mounted) {
      Get.snackbar(
        'Error',
        controller.errorMessage.isNotEmpty
            ? controller.errorMessage
            : 'Failed to save expense',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red[100],
      );
    }
  }
}
