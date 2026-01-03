import 'package:get/get.dart';
import '../data/repositories/budget_repository.dart';
import '../data/models/trip.dart';

/// Controller for Dashboard Screen
class DashboardController extends GetxController {
  final BudgetRepository _repository;

  DashboardController(this._repository);

  // Observable state
  final _isLoading = true.obs;
  final _totalBudget = 0.0.obs;
  final _actualSpent = 0.0.obs;
  final _frozenReserved = 0.0.obs;
  final _remaining = 0.0.obs;
  final _currency = 'CNY'.obs;
  final _upcomingTrips = <Trip>[].obs;
  final _errorMessage = ''.obs;

  // Getters
  bool get isLoading => _isLoading.value;
  double get totalBudget => _totalBudget.value;
  double get actualSpent => _actualSpent.value;
  double get frozenReserved => _frozenReserved.value;
  double get remaining => _remaining.value;
  String get currency => _currency.value;
  List<Trip> get upcomingTrips => _upcomingTrips;
  String get errorMessage => _errorMessage.value;

  double get totalCommitted => actualSpent + frozenReserved;
  double get percentageUsed =>
      totalBudget > 0 ? (totalCommitted / totalBudget) * 100 : 0;

  @override
  void onInit() {
    super.onInit();
    loadDashboardData();
  }

  /// Load budget summary and upcoming trips
  Future<void> loadDashboardData() async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      final currentYear = DateTime.now().year;

      // Load budget summary
      final summary = await _repository.calculateBudgetSummary(currentYear);
      _totalBudget.value = summary.totalBudget;
      _actualSpent.value = summary.actualSpent;
      _frozenReserved.value = summary.frozenReserved;
      _remaining.value = summary.remaining;
      _currency.value = summary.currency;

      // Load upcoming trips
      final trips = await _repository.getUpcomingTrips();
      _upcomingTrips.value = trips;
    } catch (e) {
      _errorMessage.value = 'Failed to load dashboard: $e';
      print('Dashboard load error: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  /// Refresh data
  @override
  Future<void> refresh() => loadDashboardData();
}
