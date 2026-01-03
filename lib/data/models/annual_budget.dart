class AnnualBudget {
  final int? id;
  final int year;
  final double totalAmount;
  final String currency;
  final DateTime? createdAt;

  AnnualBudget({
    this.id,
    required this.year,
    required this.totalAmount,
    this.currency = 'CNY',
    this.createdAt,
  });

  factory AnnualBudget.fromJson(Map<String, dynamic> json) {
    return AnnualBudget(
      id: json['id'] as int?,
      year: json['year'] as int,
      totalAmount: (json['total_amount'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'CNY',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'year': year,
      'total_amount': totalAmount,
      'currency': currency,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }

  AnnualBudget copyWith({
    int? id,
    int? year,
    double? totalAmount,
    String? currency,
    DateTime? createdAt,
  }) {
    return AnnualBudget(
      id: id ?? this.id,
      year: year ?? this.year,
      totalAmount: totalAmount ?? this.totalAmount,
      currency: currency ?? this.currency,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
