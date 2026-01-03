import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/trip.dart';
import '../../logic/trip_controller.dart';
import '../widgets/trip_card_widget.dart';

class TripListScreen extends GetView<TripController> {
  const TripListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trips'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          _buildStatusFilter(context),
          Expanded(
            child: Obx(() {
              if (controller.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.errorMessage.isNotEmpty) {
                return _buildErrorView(context);
              }

              if (controller.filteredTrips.isEmpty) {
                return _buildEmptyView(context);
              }

              return RefreshIndicator(
                onRefresh: controller.refresh,
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: controller.filteredTrips.length,
                  itemBuilder: (context, index) {
                    final trip = controller.filteredTrips[index];
                    return Dismissible(
                      key: Key('trip_${trip.id}'),
                      direction: DismissDirection.endToStart,
                      confirmDismiss: (direction) => _confirmDelete(context, trip),
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      child: TripCardWidget(
                        trip: trip,
                        totalCost: trip.id != null
                            ? controller.getTripCost(trip.id!)
                            : null,
                        onTap: () {
                          Get.toNamed('/trip-detail', arguments: trip);
                        },
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.toNamed('/trip-form')?.then((_) => controller.refresh());
        },
        tooltip: 'Add Trip',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildStatusFilter(BuildContext context) {
    return Obx(() => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              _buildFilterChip(context, 'all', 'All'),
              _buildFilterChip(context, 'wishlist', 'Wishlist'),
              _buildFilterChip(context, 'planning', 'Planning'),
              _buildFilterChip(context, 'booked', 'Booked'),
              _buildFilterChip(context, 'completed', 'Completed'),
            ],
          ),
        ));
  }

  Widget _buildFilterChip(BuildContext context, String status, String label) {
    final isSelected = controller.selectedStatus == status;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => controller.setStatusFilter(status),
      ),
    );
  }

  Widget _buildErrorView(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            controller.errorMessage,
            style: const TextStyle(color: Colors.red),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: controller.refresh,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyView(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.luggage,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            controller.selectedStatus == 'all'
                ? 'No trips yet'
                : 'No ${controller.selectedStatus} trips',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap + to add your first trip',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[500],
                ),
          ),
        ],
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context, Trip trip) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Trip?'),
        content: Text(
          'Are you sure you want to delete "${trip.title}"? This will also delete all associated expenses.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (trip.id != null) {
                final success = await controller.deleteTrip(trip.id!);
                if (context.mounted) {
                  Navigator.of(context).pop(success);
                  if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Trip deleted')),
                    );
                  }
                }
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
