import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../core/constants.dart';
import '../../data/models/trip.dart';
import '../../data/repositories/budget_repository.dart';
import '../../logic/trip_detail_controller.dart';
import '../widgets/status_badge_widget.dart';
import '../widgets/expense_list_widget.dart';

class TripDetailScreen extends StatelessWidget {
  const TripDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Trip trip = Get.arguments as Trip;
    final repository = Get.find<BudgetRepository>();
    
    // Create controller for this trip
    final controller = Get.put(
      TripDetailController(repository, trip),
      tag: 'trip_${trip.id}',
    );

    final currencyFormat = NumberFormat.currency(
      symbol: AppConstants.currencySymbol,
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(trip.title),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Get.toNamed('/trip-form', arguments: trip)
                  ?.then((_) => Get.find<TripDetailController>(tag: 'trip_${trip.id}').refresh());
            },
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
              _buildTripHeader(context, trip, currencyFormat),
              const SizedBox(height: 24),
              _buildCostSummary(context, controller, currencyFormat),
              const SizedBox(height: 24),
              _buildExpensesSection(context, controller),
            ],
          ),
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.toNamed('/expense-form', arguments: {'trip': trip})
              ?.then((_) => controller.refresh());
        },
        tooltip: 'Add Expense',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTripHeader(
    BuildContext context,
    Trip trip,
    NumberFormat currencyFormat,
  ) {
    final dateFormat = DateFormat(AppConstants.dateFormat);

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    trip.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                StatusBadge(status: trip.status.name, fontSize: 12),
              ],
            ),
            const SizedBox(height: 12),
            if (trip.startDate != null && trip.endDate != null) ...[
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    '${dateFormat.format(trip.startDate!)} - ${dateFormat.format(trip.endDate!)}',
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: AppConstants.priorityColors[trip.priority.name],
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text('${trip.priority.name.toUpperCase()} Priority'),
              ],
            ),
            if (trip.notes != null && trip.notes!.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              Text(
                trip.notes!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCostSummary(
    BuildContext context,
    TripDetailController controller,
    NumberFormat currencyFormat,
  ) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cost Summary',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildCostItem(
                  context,
                  'Estimated',
                  currencyFormat.format(controller.totalEstimated),
                  Colors.blue,
                ),
                _buildCostItem(
                  context,
                  'Paid',
                  currencyFormat.format(controller.totalPaid),
                  Colors.red,
                ),
                _buildCostItem(
                  context,
                  'Unpaid',
                  currencyFormat.format(controller.totalUnpaid),
                  Colors.orange,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCostItem(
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

  Widget _buildExpensesSection(
    BuildContext context,
    TripDetailController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Expenses (${controller.expenses.length})',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        ExpenseListWidget(
          expenses: controller.expenses,
          onTap: (expense) {
            Get.toNamed('/expense-form', arguments: {
              'trip': controller.trip,
              'expense': expense,
            })?.then((_) => controller.refresh());
          },
          onTogglePaid: (expense) => controller.togglePaidStatus(expense),
          onDelete: (expense) {
            if (expense.id != null) {
              controller.deleteExpense(expense.id!);
            }
          },
        ),
      ],
    );
  }
}
