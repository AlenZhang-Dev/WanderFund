import 'package:flutter/material.dart';

/// App-wide constants
class AppConstants {
  // Colors for trip status badges
  static const Map<String, Color> statusColors = {
    'wishlist': Color(0xFF9C27B0), // Purple
    'planning': Color(0xFF2196F3), // Blue
    'booked': Color(0xFF4CAF50),   // Green
    'completed': Color(0xFF757575), // Gray
  };

  // Colors for priority
  static const Map<String, Color> priorityColors = {
    'low': Color(0xFF4CAF50),    // Green
    'medium': Color(0xFFFFA726), // Orange
    'high': Color(0xFFF44336),   // Red
  };

  // Date formats
  static const String dateFormat = 'MMM dd, yyyy';
  static const String dateFormatShort = 'MMM dd';
  
  // Currency
  static const String defaultCurrency = 'CNY';
  static const String currencySymbol = '¥';
  
  // Default values
  static const int currentYear = 2026;
  static const double defaultBudget = 50000.0;
  
  // UI Constants
  static const double cardElevation = 2.0;
  static const double cardBorderRadius = 12.0;
  static const double buttonBorderRadius = 8.0;
  
  // Expense categories with icons
  static const Map<String, IconData> categoryIcons = {
    'flight': Icons.flight,
    'hotel': Icons.hotel,
    'food': Icons.restaurant,
    'activity': Icons.local_activity,
    'other': Icons.more_horiz,
  };
}
