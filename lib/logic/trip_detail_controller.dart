import 'package:get/get.dart';
import '../data/repositories/budget_repository.dart';
import '../data/models/trip.dart';
import '../data/models/expense.dart';

/// Controller for Trip Detail and Expense Management
class TripDetailController extends GetxController {
  final BudgetRepository _repository;
  final Trip trip;

  TripDetailController(this._repository, this.trip);

  // Observable state
  final _isLoading = true.obs;
  final _expenses = <Expense>[].obs;
  final _errorMessage = ''.obs;

  // Getters
  bool get isLoading => _isLoading.value;
  List<Expense> get expenses => _expenses;
  String get errorMessage => _errorMessage.value;

  // Calculate totals
  double get totalEstimated {
    return _expenses.fold<double>(0, (sum, expense) => sum + expense.estimatedCost);
  }

  double get totalActual {
    return _expenses.fold<double>(
      0,
      (sum, expense) => sum + (expense.actualCost ?? expense.estimatedCost),
    );
  }

  double get totalPaid {
    return _expenses
        .where((e) => e.isPaid)
        .fold<double>(0, (sum, expense) => sum + expense.effectiveCost);
  }

  double get totalUnpaid {
    return _expenses
        .where((e) => !e.isPaid)
        .fold<double>(0, (sum, expense) => sum + expense.estimatedCost);
  }

  // Get expenses grouped by category
  Map<ExpenseCategory, List<Expense>> get expensesByCategory {
    final Map<ExpenseCategory, List<Expense>> grouped = {};
    for (var expense in _expenses) {
      if (!grouped.containsKey(expense.category)) {
        grouped[expense.category] = [];
      }
      grouped[expense.category]!.add(expense);
    }
    return grouped;
  }

  @override
  void onInit() {
    super.onInit();
    loadExpenses();
  }

  /// Load expenses for the trip
  Future<void> loadExpenses() async {
    if (trip.id == null) {
      _errorMessage.value = 'Trip ID not found';
      return;
    }

    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      final expenses = await _repository.getExpensesForTrip(trip.id!);
      _expenses.value = expenses;
    } catch (e) {
      _errorMessage.value = 'Failed to load expenses: $e';
      print('Expense load error: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  /// Add a new expense
  Future<bool> addExpense(Expense expense) async {
    try {
      final newExpense = await _repository.upsertExpense(expense);
      _expenses.add(newExpense);
      _expenses.sort((a, b) => (b.createdAt ?? DateTime.now())
          .compareTo(a.createdAt ?? DateTime.now()));
      return true;
    } catch (e) {
      _errorMessage.value = 'Failed to add expense: $e';
      print('Add expense error: $e');
      return false;
    }
  }

  /// Update an existing expense
  Future<bool> updateExpense(Expense expense) async {
    try {
      final updatedExpense = await _repository.upsertExpense(expense);
      final index = _expenses.indexWhere((e) => e.id == updatedExpense.id);
      if (index != -1) {
        _expenses[index] = updatedExpense;
      }
      return true;
    } catch (e) {
      _errorMessage.value = 'Failed to update expense: $e';
      print('Update expense error: $e');
      return false;
    }
  }

  /// Toggle paid status of an expense
  Future<bool> togglePaidStatus(Expense expense) async {
    final updatedExpense = expense.copyWith(isPaid: !expense.isPaid);
    return updateExpense(updatedExpense);
  }

  /// Delete an expense
  Future<bool> deleteExpense(int expenseId) async {
    try {
      await _repository.deleteExpense(expenseId);
      _expenses.removeWhere((expense) => expense.id == expenseId);
      return true;
    } catch (e) {
      _errorMessage.value = 'Failed to delete expense: $e';
      print('Delete expense error: $e');
      return false;
    }
  }

  /// Refresh data
  @override
  Future<void> refresh() => loadExpenses();
}
