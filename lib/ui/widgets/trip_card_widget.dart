import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants.dart';
import '../../data/models/trip.dart';
import 'status_badge_widget.dart';

/// Reusable trip card component
class TripCardWidget extends StatelessWidget {
  final Trip trip;
  final double? totalCost;
  final VoidCallback onTap;

  const TripCardWidget({
    super.key,
    required this.trip,
    this.totalCost,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat(AppConstants.dateFormat);
    final currencyFormat = NumberFormat.currency(
      symbol: AppConstants.currencySymbol,
      decimalDigits: 0,
    );

    return Card(
      elevation: AppConstants.cardElevation,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title and Status
              Row(
                children: [
                  Expanded(
                    child: Text(
                      trip.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(status: trip.status.name),
                ],
              ),
              const SizedBox(height: 8),
              
              // Dates
              if (trip.startDate != null && trip.endDate != null)
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      '${dateFormat.format(trip.startDate!)} - ${dateFormat.format(trip.endDate!)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              
              if (trip.startDate == null || trip.endDate == null)
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      'Dates not set',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontStyle: FontStyle.italic,
                            color: Colors.grey,
                          ),
                    ),
                  ],
                ),
              
              // Priority and Cost
              const SizedBox(height: 8),
              Row(
                children: [
                  // Priority indicator
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: AppConstants.priorityColors[trip.priority.name] ?? Colors.grey,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${trip.priority.name} priority',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Spacer(),
                  
                  // Total cost
                  if (totalCost != null && totalCost! > 0)
                    Text(
                      currencyFormat.format(totalCost),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
