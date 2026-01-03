import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants.dart';
import '../../data/models/expense.dart';

/// Reusable expense list widget
class ExpenseListWidget extends StatelessWidget {
  final List<Expense> expenses;
  final Function(Expense) onTap;
  final Function(Expense) onTogglePaid;
  final Function(Expense) onDelete;

  const ExpenseListWidget({
    super.key,
    required this.expenses,
    required this.onTap,
    required this.onTogglePaid,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (expenses.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.receipt_long, size: 48, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(
                'No expenses yet',
                style: TextStyle(color: Colors.grey[600], fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    // Group expenses by category
    final Map<ExpenseCategory, List<Expense>> grouped = {};
    for (var expense in expenses) {
      if (!grouped.containsKey(expense.category)) {
        grouped[expense.category] = [];
      }
      grouped[expense.category]!.add(expense);
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: grouped.length,
      itemBuilder: (context, index) {
        final category = grouped.keys.elementAt(index);
        final categoryExpenses = grouped[category]!;
        
        return _buildCategorySection(
          context,
          category,
          categoryExpenses,
        );
      },
    );
  }

  Widget _buildCategorySection(
    BuildContext context,
    ExpenseCategory category,
    List<Expense> categoryExpenses,
  ) {
    final currencyFormat = NumberFormat.currency(
      symbol: AppConstants.currencySymbol,
      decimalDigits: 0,
    );

    final totalEstimated = categoryExpenses.fold<double>(
      0,
      (sum, e) => sum + e.estimatedCost,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Icon(
                AppConstants.categoryIcons[category.name],
                size: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                category.name.toUpperCase(),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
              const Spacer(),
              Text(
                currencyFormat.format(totalEstimated),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
            ],
          ),
        ),
        ...categoryExpenses.map((expense) => _buildExpenseCard(
              context,
              expense,
              currencyFormat,
            )),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildExpenseCard(
    BuildContext context,
    Expense expense,
    NumberFormat currencyFormat,
  ) {
    final isOverBudget = expense.isOverBudget;
    final isPaid = expense.isPaid;

    Color statusColor;
    if (!isPaid) {
      statusColor = Colors.grey;
    } else if (isOverBudget) {
      statusColor = Colors.red;
    } else {
      statusColor = Colors.green;
    }

    return Dismissible(
      key: Key('expense_${expense.id}'),
      background: Container(
        color: Colors.blue,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        child: const Icon(Icons.edit, color: Colors.white),
      ),
      secondaryBackground: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.endToStart) {
          // Delete
          return await _showDeleteConfirmation(context, expense);
        } else {
          // Edit
          onTap(expense);
          return false;
        }
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: ListTile(
          leading: Checkbox(
            value: isPaid,
            onChanged: (_) => onTogglePaid(expense),
          ),
          title: Text(
            expense.itemName,
            style: TextStyle(
              decoration: isPaid ? TextDecoration.lineThrough : null,
            ),
          ),
          subtitle: Row(
            children: [
              Text('Est: ${currencyFormat.format(expense.estimatedCost)}'),
              if (expense.actualCost != null) ...[
                const SizedBox(width: 8),
                Text(
                  'Act: ${currencyFormat.format(expense.actualCost)}',
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ],
          ),
          trailing: Icon(
            isPaid ? Icons.check_circle : Icons.schedule,
            color: statusColor,
          ),
          onTap: () => onTap(expense),
        ),
      ),
    );
  }

  Future<bool> _showDeleteConfirmation(
    BuildContext context,
    Expense expense,
  ) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete Expense?'),
            content: Text('Delete "${expense.itemName}"?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  onDelete(expense);
                  Navigator.of(context).pop(true);
                },
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;
  }
}
