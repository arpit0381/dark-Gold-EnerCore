import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static final DateFormat _timeFormat = DateFormat('hh:mm a');
  static final DateFormat _dateFormat = DateFormat('dd MMM yyyy');
  static final DateFormat _dateTimeFormat = DateFormat('dd MMM yyyy, hh:mm a');
  static final DateFormat _fileNameFormat = DateFormat('dd_MMM_yyyy');

  /// Format DateTime to "hh:mm a" (e.g., 09:23 AM)
  static String formatTime(DateTime dateTime) {
    return _timeFormat.format(dateTime);
  }

  /// Format current time to "hh:mm a"
  static String currentTime() {
    return _timeFormat.format(DateTime.now());
  }

  /// Format DateTime to "dd MMM yyyy" (eg. 09 Mar 2024)
  static String formatDate(DateTime dateTime) {
    return _dateFormat.format(dateTime);
  }

  /// Format DateTime to full "dd MMM yyyy, hh:mm a"
  static String formatDateTime(DateTime dateTime) {
    return _dateTimeFormat.format(dateTime);
  }

  /// Format for file name "dd_MMM_yyyy"
  static String formatForFileName(DateTime dateTime) {
    return _fileNameFormat.format(dateTime);
  }

  /// Format today for filename
  static String todayForFileName() {
    return _fileNameFormat.format(DateTime.now());
  }
}
