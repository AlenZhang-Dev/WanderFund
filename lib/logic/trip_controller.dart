import 'package:get/get.dart';
import '../data/repositories/budget_repository.dart';
import '../data/models/trip.dart';

/// Controller for Trip Management
class TripController extends GetxController {
  final BudgetRepository _repository;

  TripController(this._repository);

  // Observable state
  final _isLoading = true.obs;
  final _allTrips = <Trip>[].obs;
  final _tripCosts = <int, double>{}.obs; // Map of trip ID to total cost
  final _errorMessage = ''.obs;
  final _selectedStatus = 'all'.obs;

  // Getters
  bool get isLoading => _isLoading.value;
  List<Trip> get allTrips => _allTrips;
  String get errorMessage => _errorMessage.value;
  String get selectedStatus => _selectedStatus.value;

  // Get filtered trips based on selected status
  List<Trip> get filteredTrips {
    if (_selectedStatus.value == 'all') {
      return _allTrips;
    }
    return _allTrips
        .where((trip) => trip.status.name == _selectedStatus.value)
        .toList();
  }

  // Get trips by status
  List<Trip> getTripsByStatus(TripStatus status) {
    return _allTrips.where((trip) => trip.status == status).toList();
  }

  double getTripCost(int tripId) {
    return _tripCosts[tripId] ?? 0.0;
  }

  @override
  void onInit() {
    super.onInit();
    loadTrips();
  }

  /// Load all trips and their costs
  Future<void> loadTrips() async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      final trips = await _repository.getAllTrips();
      _allTrips.value = trips;

      // Load costs for each trip
      for (var trip in trips) {
        if (trip.id != null) {
          final cost = await _repository.getTripTotalCost(trip.id!);
          _tripCosts[trip.id!] = cost;
        }
      }
    } catch (e) {
      _errorMessage.value = 'Failed to load trips: $e';
      print('Trip load error: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  /// Set status filter
  void setStatusFilter(String status) {
    _selectedStatus.value = status;
  }

  /// Add a new trip
  Future<bool> addTrip(Trip trip) async {
    try {
      final newTrip = await _repository.upsertTrip(trip);
      _allTrips.add(newTrip);
      _allTrips.sort((a, b) => (b.createdAt ?? DateTime.now())
          .compareTo(a.createdAt ?? DateTime.now()));
      return true;
    } catch (e) {
      _errorMessage.value = 'Failed to add trip: $e';
      print('Add trip error: $e');
      return false;
    }
  }

  /// Update an existing trip
  Future<bool> updateTrip(Trip trip) async {
    try {
      final updatedTrip = await _repository.upsertTrip(trip);
      final index = _allTrips.indexWhere((t) => t.id == updatedTrip.id);
      if (index != -1) {
        _allTrips[index] = updatedTrip;
      }
      return true;
    } catch (e) {
      _errorMessage.value = 'Failed to update trip: $e';
      print('Update trip error: $e');
      return false;
    }
  }

  /// Delete a trip
  Future<bool> deleteTrip(int tripId) async {
    try {
      await _repository.deleteTrip(tripId);
      _allTrips.removeWhere((trip) => trip.id == tripId);
      _tripCosts.remove(tripId);
      return true;
    } catch (e) {
      _errorMessage.value = 'Failed to delete trip: $e';
      print('Delete trip error: $e');
      return false;
    }
  }

  /// Refresh data
  @override
  Future<void> refresh() => loadTrips();
}
