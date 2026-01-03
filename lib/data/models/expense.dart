enum ExpenseCategory {
  flight,
  hotel,
  food,
  activity,
  other;

  @override
  String toString() => name;
}

class Expense {
  final int? id;
  final int? tripId;
  final String itemName;
  final ExpenseCategory category;
  final bool isPaid;
  final double estimatedCost;
  final double? actualCost;
  final DateTime? createdAt;

  Expense({
    this.id,
    this.tripId,
    required this.itemName,
    required this.category,
    this.isPaid = false,
    required this.estimatedCost,
    this.actualCost,
    this.createdAt,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] as int?,
      tripId: json['trip_id'] as int?,
      itemName: json['item_name'] as String,
      category: ExpenseCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => ExpenseCategory.other,
      ),
      isPaid: json['is_paid'] as bool? ?? false,
      estimatedCost: (json['estimated_cost'] as num).toDouble(),
      actualCost: json['actual_cost'] != null
          ? (json['actual_cost'] as num).toDouble()
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (tripId != null) 'trip_id': tripId,
      'item_name': itemName,
      'category': category.name,
      'is_paid': isPaid,
      'estimated_cost': estimatedCost,
      if (actualCost != null) 'actual_cost': actualCost,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }

  Expense copyWith({
    int? id,
    int? tripId,
    String? itemName,
    ExpenseCategory? category,
    bool? isPaid,
    double? estimatedCost,
    double? actualCost,
    DateTime? createdAt,
  }) {
    return Expense(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      itemName: itemName ?? this.itemName,
      category: category ?? this.category,
      isPaid: isPaid ?? this.isPaid,
      estimatedCost: estimatedCost ?? this.estimatedCost,
      actualCost: actualCost ?? this.actualCost,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Get the effective cost for budget calculations
  /// If paid, use actual_cost if available, otherwise fall back to estimated_cost
  double get effectiveCost {
    if (isPaid) {
      return actualCost ?? estimatedCost;
    }
    return estimatedCost;
  }

  /// Check if actual cost exceeds estimated cost
  bool get isOverBudget {
    if (actualCost == null) return false;
    return actualCost! > estimatedCost;
  }
}
