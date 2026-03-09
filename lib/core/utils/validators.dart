class Validators {
  Validators._();

  /// Validate that a string is not empty
  static String? requiredField(String? value, {String fieldName = 'Field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Validate an ID string
  static String? validateId(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'ID cannot be empty';
    }
    if (value.trim().length > 50) {
      return 'ID is too long';
    }
    return null;
  }

  /// Check if a file path has a valid Excel extension
  static bool isValidExcelFile(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.xlsx') || lower.endsWith('.xls');
  }

  /// Check if a QR code value looks like a valid ID
  static bool isValidQrCode(String? value) {
    if (value == null || value.trim().isEmpty) return false;
    return value.trim().length <= 100;
  }
}
