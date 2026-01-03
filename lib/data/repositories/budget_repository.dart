import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/annual_budget.dart';
import '../models/trip.dart';
import '../models/expense.dart';

/// Budget Summary Model for Dashboard
class BudgetSummary {
  final double totalBudget;
  final double actualSpent;
  final double frozenReserved;
  final double remaining;
  final String currency;

  BudgetSummary({
    required this.totalBudget,
    required this.actualSpent,
    required this.frozenReserved,
    required this.remaining,
    required this.currency,
  });

  double get totalCommitted => actualSpent + frozenReserved;
  double get percentageUsed =>
      totalBudget > 0 ? (totalCommitted / totalBudget) * 100 : 0;
}

/// Repository for managing budget-related operations
class BudgetRepository {
  final SupabaseClient _supabase;

  BudgetRepository(this._supabase);

  // ============ Annual Budget Operations ============

  /// Get or create annual budget for a specific year
  Future<AnnualBudget?> getAnnualBudget(int year) async {
    try {
      final response = await _supabase
          .from('annual_budgets')
          .select()
          .eq('year', year)
          .maybeSingle();

      if (response == null) return null;
      return AnnualBudget.fromJson(response);
    } catch (e) {
      print('Error fetching annual budget: $e');
      rethrow;
    }
  }

  /// Create or update annual budget
  Future<AnnualBudget> upsertAnnualBudget(AnnualBudget budget) async {
    try {
      final response = await _supabase
          .from('annual_budgets')
          .upsert(budget.toJson())
          .select()
          .single();

      return AnnualBudget.fromJson(response);
    } catch (e) {
      print('Error upserting annual budget: $e');
      rethrow;
    }
  }

  // ============ Trip Operations ============

  /// Get all trips
  Future<List<Trip>> getAllTrips() async {
    try {
      final response = await _supabase
          .from('trips')
          .select()
          .order('created_at', ascending: false);

      return (response as List).map((e) => Trip.fromJson(e)).toList();
    } catch (e) {
      print('Error fetching trips: $e');
      rethrow;
    }
  }

  /// Get trips by status
  Future<List<Trip>> getTripsByStatus(TripStatus status) async {
    try {
      final response = await _supabase
          .from('trips')
          .select()
          .eq('status', status.name)
          .order('created_at', ascending: false);

      return (response as List).map((e) => Trip.fromJson(e)).toList();
    } catch (e) {
      print('Error fetching trips by status: $e');
      rethrow;
    }
  }

  /// Get upcoming planned trips (planning or booked, sorted by start_date)
  Future<List<Trip>> getUpcomingTrips() async {
    try {
      final response = await _supabase
          .from('trips')
          .select()
          .inFilter('status', ['planning', 'booked'])
          .not('start_date', 'is', null)
          .order('start_date', ascending: true);

      return (response as List).map((e) => Trip.fromJson(e)).toList();
    } catch (e) {
      print('Error fetching upcoming trips: $e');
      rethrow;
    }
  }

  /// Create or update trip
  Future<Trip> upsertTrip(Trip trip) async {
    try {
      final response =
          await _supabase.from('trips').upsert(trip.toJson()).select().single();

      return Trip.fromJson(response);
    } catch (e) {
      print('Error upserting trip: $e');
      rethrow;
    }
  }

  /// Delete trip
  Future<void> deleteTrip(int tripId) async {
    try {
      await _supabase.from('trips').delete().eq('id', tripId);
    } catch (e) {
      print('Error deleting trip: $e');
      rethrow;
    }
  }

  // ============ Expense Operations ============

  /// Get all expenses for a trip
  Future<List<Expense>> getExpensesForTrip(int tripId) async {
    try {
      final response = await _supabase
          .from('expenses')
          .select()
          .eq('trip_id', tripId)
          .order('created_at', ascending: false);

      return (response as List).map((e) => Expense.fromJson(e)).toList();
    } catch (e) {
      print('Error fetching expenses: $e');
      rethrow;
    }
  }

  /// Create or update expense
  Future<Expense> upsertExpense(Expense expense) async {
    try {
      final response = await _supabase
          .from('expenses')
          .upsert(expense.toJson())
          .select()
          .single();

      return Expense.fromJson(response);
    } catch (e) {
      print('Error upserting expense: $e');
      rethrow;
    }
  }

  /// Delete expense
  Future<void> deleteExpense(int expenseId) async {
    try {
      await _supabase.from('expenses').delete().eq('id', expenseId);
    } catch (e) {
      print('Error deleting expense: $e');
      rethrow;
    }
  }

  // ============ Budget Calculation Engine ============

  /// Calculate budget summary for the current year
  Future<BudgetSummary> calculateBudgetSummary(int year) async {
    try {
      // 1. Get total budget for the year
      final annualBudget = await getAnnualBudget(year);
      if (annualBudget == null) {
        return BudgetSummary(
          totalBudget: 0,
          actualSpent: 0,
          frozenReserved: 0,
          remaining: 0,
          currency: 'CNY',
        );
      }

      // 2. Get all expenses and their associated trip status
      // We need to join expenses with trips to check trip status
      final response = await _supabase
          .from('expenses')
          .select('*, trips!inner(status)')
          .order('created_at', ascending: false);

      final expensesWithTrips = response as List;

      // 4. Calculate Actual Spent (paid expenses)
      double actualSpent = 0;
      for (var item in expensesWithTrips) {
        final expense = Expense.fromJson(item);
        final tripStatus = item['trips']['status'] as String;

        // Only count if trip is NOT in wishlist
        if (tripStatus != TripStatus.wishlist.name && expense.isPaid) {
          actualSpent += expense.effectiveCost;
        }
      }

      // 5. Calculate Frozen/Reserved (unpaid expenses for non-wishlist trips)
      double frozenReserved = 0;
      for (var item in expensesWithTrips) {
        final expense = Expense.fromJson(item);
        final tripStatus = item['trips']['status'] as String;

        // Only count if trip is NOT in wishlist and expense is NOT paid
        if (tripStatus != TripStatus.wishlist.name && !expense.isPaid) {
          frozenReserved += expense.estimatedCost;
        }
      }

      // 6. Calculate Remaining
      final remaining =
          annualBudget.totalAmount - actualSpent - frozenReserved;

      return BudgetSummary(
        totalBudget: annualBudget.totalAmount,
        actualSpent: actualSpent,
        frozenReserved: frozenReserved,
        remaining: remaining,
        currency: annualBudget.currency,
      );
    } catch (e) {
      print('Error calculating budget summary: $e');
      rethrow;
    }
  }

  /// Get total cost for a specific trip (both estimated and paid)
  Future<double> getTripTotalCost(int tripId) async {
    try {
      final expenses = await getExpensesForTrip(tripId);
      return expenses.fold<double>(
        0,
        (sum, expense) => sum + expense.effectiveCost,
      );
    } catch (e) {
      print('Error calculating trip cost: $e');
      rethrow;
    }
  }
}
