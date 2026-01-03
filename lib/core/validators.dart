/// Form validation utilities
class Validators {
  /// Validates that a field is not empty
  static String? validateRequired(String? value, {String fieldName = 'Field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Validates that a number is positive
  static String? validatePositiveNumber(String? value, {String fieldName = 'Value'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    
    final number = double.tryParse(value);
    if (number == null) {
      return '$fieldName must be a valid number';
    }
    
    if (number <= 0) {
      return '$fieldName must be greater than 0';
    }
    
    return null;
  }

  /// Validates date range (end must be after start)
  static String? validateDateRange(DateTime? startDate, DateTime? endDate) {
    if (startDate == null || endDate == null) {
      return null; // Don't validate if dates are not set
    }
    
    if (endDate.isBefore(startDate)) {
      return 'End date must be after start date';
    }
    
    return null;
  }

  /// Validates currency input
  static String? validateCurrency(String? value, {String fieldName = 'Amount'}) {
    if (value == null || value.trim().isEmpty) {
      return null; // Allow empty for optional fields
    }
    
    final number = double.tryParse(value);
    if (number == null) {
      return '$fieldName must be a valid number';
    }
    
    if (number < 0) {
      return '$fieldName cannot be negative';
    }
    
    return null;
  }

  /// Validates that dates are set if trip status is not wishlist
  static String? validateDatesForStatus(
    String status,
    DateTime? startDate,
    DateTime? endDate,
  ) {
    if (status == 'wishlist') {
      return null; // Dates not required for wishlist
    }
    
    if (startDate == null || endDate == null) {
      return 'Start and end dates are required for ${status} trips';
    }
    
    return null;
  }
}
