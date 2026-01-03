import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../data/models/trip.dart';
import '../../logic/dashboard_controller.dart';

class DashboardScreen extends GetView<DashboardController> {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('WanderFund'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Budget Settings',
            onPressed: () => Get.toNamed('/budget-settings'),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.errorMessage.isNotEmpty) {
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

        return RefreshIndicator(
          onRefresh: controller.refresh,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildBudgetOverview(context),
              const SizedBox(height: 24),
              _buildProgressBar(context),
              const SizedBox(height: 24),
              _buildRemainingBudget(context),
              const SizedBox(height: 32),
              _buildUpcomingTrips(context),
            ],
          ),
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.toNamed('/trip-form')?.then((_) => controller.refresh());
        },
        tooltip: 'Add Trip',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBudgetOverview(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      symbol: controller.currency,
      decimalDigits: 0,
    );

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Budget Overview ${DateTime.now().year}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildBudgetItem(
                  context,
                  'Total',
                  currencyFormat.format(controller.totalBudget),
                  Colors.blue,
                ),
                _buildBudgetItem(
                  context,
                  'Spent',
                  currencyFormat.format(controller.actualSpent),
                  Colors.red,
                ),
                _buildBudgetItem(
                  context,
                  'Reserved',
                  currencyFormat.format(controller.frozenReserved),
                  Colors.orange,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBudgetItem(
    BuildContext context,
    String label,
    String amount,
    Color color,
  ) {
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 4),
        Text(
          amount,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }

  Widget _buildProgressBar(BuildContext context) {
    final totalBudget = controller.totalBudget;
    final actualSpent = controller.actualSpent;
    final frozenReserved = controller.frozenReserved;

    // Calculate percentages
    final spentPercentage = totalBudget > 0 ? actualSpent / totalBudget : 0.0;
    final reservedPercentage =
        totalBudget > 0 ? frozenReserved / totalBudget : 0.0;

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Budget Allocation',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                height: 24,
                child: Stack(
                  children: [
                    Container(color: Colors.grey[300]),
                    FractionallySizedBox(
                      widthFactor: (spentPercentage + reservedPercentage)
                          .clamp(0.0, 1.0),
                      child: Container(color: Colors.orange[300]),
                    ),
                    FractionallySizedBox(
                      widthFactor: spentPercentage.clamp(0.0, 1.0),
                      child: Container(color: Colors.red[400]),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${controller.percentageUsed.toStringAsFixed(1)}% committed',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRemainingBudget(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      symbol: controller.currency,
      decimalDigits: 0,
    );

    final isOverBudget = controller.remaining < 0;

    return Card(
      elevation: 4,
      color: isOverBudget ? Colors.red[50] : Colors.green[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(
              isOverBudget ? Icons.warning : Icons.check_circle,
              size: 48,
              color: isOverBudget ? Colors.red : Colors.green,
            ),
            const SizedBox(height: 8),
            Text(
              'Remaining Budget',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              currencyFormat.format(controller.remaining),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: isOverBudget ? Colors.red : Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingTrips(BuildContext context) {
    if (controller.upcomingTrips.isEmpty) {
      return Card(
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(Icons.beach_access, size: 48, color: Colors.grey[400]),
              const SizedBox(height: 8),
              Text(
                'No upcoming trips planned',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
            ],
          ),
        ),
      );
    }

     return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Upcoming Trips',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            TextButton(
              onPressed: () => Get.toNamed('/trips'),
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...controller.upcomingTrips.map((trip) => _buildTripCard(context, trip)),
      ],
    );
  }

  Widget _buildTripCard(BuildContext context, trip) {
    final dateFormat = DateFormat('MMM dd, yyyy');
    final startDate =
        trip.startDate != null ? dateFormat.format(trip.startDate!) : 'TBD';
    final endDate =
        trip.endDate != null ? dateFormat.format(trip.endDate!) : 'TBD';

    Color statusColor;
    switch (trip.status) {
      case TripStatus.planning:
        statusColor = Colors.blue;
        break;
      case TripStatus.booked:
        statusColor = Colors.green;
        break;
      default:
        statusColor = Colors.grey;
    }

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: statusColor,
          child: const Icon(Icons.flight, color: Colors.white),
        ),
        title: Text(trip.title),
        subtitle: Text('$startDate - $endDate'),
        trailing: Chip(
          label: Text(
            trip.status.name.toUpperCase(),
            style: const TextStyle(fontSize: 10),
          ),
          backgroundColor: statusColor.withOpacity(0.2),
        ),
        onTap: () {
          // Navigate to trip details (placeholder for now)
          Get.toNamed('/trips');
        },
      ),
    );
  }
}
