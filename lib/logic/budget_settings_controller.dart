import 'package:get/get.dart';
import '../data/repositories/budget_repository.dart';
import '../data/models/annual_budget.dart';
import 'dashboard_controller.dart';

/// Controller for Budget Settings
class BudgetSettingsController extends GetxController {
  final BudgetRepository _repository;

  BudgetSettingsController(this._repository);

  // Observable state
  final _isLoading = true.obs;
  final _currentBudget = Rx<AnnualBudget?>(null);
  final _errorMessage = ''.obs;
  final _isSaving = false.obs;

  // Getters
  bool get isLoading => _isLoading.value;
  AnnualBudget? get currentBudget => _currentBudget.value;
  String get errorMessage => _errorMessage.value;
  bool get isSaving => _isSaving.value;

  @override
  void onInit() {
    super.onInit();
    loadBudget();
  }

  /// Load budget for current year
  Future<void> loadBudget() async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      final currentYear = DateTime.now().year;
      final budget = await _repository.getAnnualBudget(currentYear);
      _currentBudget.value = budget;
    } catch (e) {
      _errorMessage.value = 'Failed to load budget: $e';
      print('Budget load error: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  /// Save or update budget
  Future<bool> saveBudget(int year, double amount, String currency) async {
    try {
      _isSaving.value = true;
      _errorMessage.value = '';

      final budget = AnnualBudget(
        id: _currentBudget.value?.id,
        year: year,
        totalAmount: amount,
        currency: currency,
      );

      final savedBudget = await _repository.upsertAnnualBudget(budget);
      _currentBudget.value = savedBudget;

      // Refresh dashboard
      final dashboardController = Get.find<DashboardController>();
      await dashboardController.refresh();

      return true;
    } catch (e) {
      _errorMessage.value = 'Failed to save budget: $e';
      print('Budget save error: $e');
      return false;
    } finally {
      _isSaving.value = false;
    }
  }

  /// Refresh data
  @override
  Future<void> refresh() => loadBudget();
}
