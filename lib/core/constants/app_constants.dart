class AppConstants {
  AppConstants._();

  // App Identity
  static const String appName = 'EnerCore';
  static const String appTagline = 'Entry Management System';
  static const String appCompany = 'EnerCore Energy Pvt. Ltd.';
  static const String appVersion = '1.0.0';

  // Database
  static const String dbName = 'enercore_entry.db';
  static const int dbVersion = 1;
  static const String tableAttendanceUsers = 'entry_personnel';

  // Column names
  static const String colId = 'id';
  static const String colName = 'name';
  static const String colDepartment = 'department';
  static const String colIsPresent = 'isPresent';
  static const String colMarkedTime = 'markedTime';

  // File
  static const String exportFilePrefix = 'enercore_entry_';
  static const String exportFileExtension = '.xlsx';

  // Excel columns
  static const List<String> excelHeaders = [
    'Employee ID',
    'Full Name',
    'Department',
    'Check-In Status',
    'Check-In Time',
  ];

  // Limits
  static const int recentScansLimit = 5;
  static const int previewRowsLimit = 5;

  // Durations
  static const int snackbarDurationSeconds = 3;
  static const Duration scannerResumeDelay = Duration(seconds: 2);
  static const Duration splashDuration = Duration(milliseconds: 3000);

  // Routes
  static const String routeSplash = '/';
  static const String routeHome = '/home';
  static const String routeUpload = '/upload';
  static const String routeScanner = '/scanner';
  static const String routeAttendance = '/attendance';
  static const String routeExport = '/export';

  // Messages
  static const String msgImportSuccess =
      'personnel records imported successfully';
  static const String msgAlreadyMarked = 'Already checked in';
  static const String msgNotFound = 'Employee ID not found in system';
  static const String msgMarkedSuccess = 'Check-in recorded successfully!';
  static const String msgExportSuccess = 'Report exported successfully!';
  static const String msgClearDataWarning =
      'This will replace all existing personnel data. Continue?';
  static const String msgNoCameraPermission =
      'Camera permission is required for QR scanning.';
  static const String msgNoDataToExport = 'No data available to export.';
}
