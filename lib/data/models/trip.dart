enum TripStatus {
  wishlist,
  planning,
  booked,
  completed;

  @override
  String toString() => name;
}

enum Priority {
  low,
  medium,
  high;

  @override
  String toString() => name;
}

class Trip {
  final int? id;
  final String title;
  final TripStatus status;
  final DateTime? startDate;
  final DateTime? endDate;
  final Priority priority;
  final String? notes;
  final DateTime? createdAt;

  Trip({
    this.id,
    required this.title,
    required this.status,
    this.startDate,
    this.endDate,
    this.priority = Priority.medium,
    this.notes,
    this.createdAt,
  });

  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: json['id'] as int?,
      title: json['title'] as String,
      status: TripStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => TripStatus.wishlist,
      ),
      startDate: json['start_date'] != null
          ? DateTime.parse(json['start_date'] as String)
          : null,
      endDate: json['end_date'] != null
          ? DateTime.parse(json['end_date'] as String)
          : null,
      priority: Priority.values.firstWhere(
        (e) => e.name == (json['priority'] ?? 'medium'),
        orElse: () => Priority.medium,
      ),
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'status': status.name,
      if (startDate != null)
        'start_date': startDate!.toIso8601String().split('T')[0],
      if (endDate != null)
        'end_date': endDate!.toIso8601String().split('T')[0],
      'priority': priority.name,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }

  Trip copyWith({
    int? id,
    String? title,
    TripStatus? status,
    DateTime? startDate,
    DateTime? endDate,
    Priority? priority,
    String? notes,
    DateTime? createdAt,
  }) {
    return Trip(
      id: id ?? this.id,
      title: title ?? this.title,
      status: status ?? this.status,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      priority: priority ?? this.priority,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Check if the trip reserves budget (not in wishlist)
  bool get reservesBudget => status != TripStatus.wishlist;
}
