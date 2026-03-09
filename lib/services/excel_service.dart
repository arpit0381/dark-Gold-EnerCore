import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';

import '../models/user_model.dart';

class ExcelService {
  ExcelService._();
  static final ExcelService instance = ExcelService._();

  /// Read an Excel (.xlsx) file and return a list of UserModels.
  /// Expects columns: 0=ID, 1=Name, 2=Department (row 0 is header, skipped).
  Future<List<UserModel>> readExcelFile(String filePath) async {
    try {
      final bytes = File(filePath).readAsBytesSync();
      return _parseBytes(bytes);
    } catch (e) {
      throw Exception('Failed to read Excel file: $e');
    }
  }

  /// Read Excel from raw bytes (used on web where path is unavailable)
  List<UserModel> readExcelBytes(List<int> bytes) {
    try {
      return _parseBytes(bytes);
    } catch (e) {
      throw Exception('Failed to parse Excel data: $e');
    }
  }

  List<UserModel> _parseBytes(List<int> bytes) {
    final excel = Excel.decodeBytes(bytes);
    final sheetName = excel.tables.keys.first;
    final sheet = excel.tables[sheetName];
    if (sheet == null) throw Exception('No sheet found in Excel file.');

    final users = <UserModel>[];
    final rows = sheet.rows;
    for (int i = 1; i < rows.length; i++) {
      final row = rows[i];
      if (row.isEmpty) continue;
      final id = _cellValue(row, 0);
      final name = _cellValue(row, 1);
      final department = _cellValue(row, 2);
      if (id.isEmpty || name.isEmpty) continue;
      users.add(UserModel(
        id: id,
        name: name,
        department: department.isEmpty ? 'Unknown' : department,
        isPresent: false,
      ));
    }
    return users;
  }

  String _cellValue(List<Data?> row, int index) {
    if (index >= row.length) return '';
    final cell = row[index];
    if (cell == null) return '';
    final val = cell.value;
    if (val == null) return '';
    return val.toString().trim();
  }

  /// Export attendance list to an Excel file. Returns the file path.
  Future<String> exportAttendance(List<UserModel> users) async {
    try {
      final excel = Excel.createExcel();
      final sheetName = 'Attendance';

      // Excel.createExcel() creates a default 'Sheet1' — rename or use it
      excel.rename('Sheet1', sheetName);
      final sheet = excel[sheetName];

      // Header row styling
      final headers = ['ID', 'Name', 'Department', 'Status', 'Time'];
      for (int col = 0; col < headers.length; col++) {
        final cell = sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0),
        );
        cell.value = TextCellValue(headers[col]);
        cell.cellStyle = CellStyle(
          bold: true,
          backgroundColorHex: ExcelColor.fromHexString('#3F51B5'),
          fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
          horizontalAlign: HorizontalAlign.Center,
        );
      }

      // Data rows
      for (int i = 0; i < users.length; i++) {
        final user = users[i];
        final rowIndex = i + 1;

        sheet
            .cell(
              CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex),
            )
            .value = TextCellValue(
          user.id,
        );

        sheet
            .cell(
              CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex),
            )
            .value = TextCellValue(
          user.name,
        );

        sheet
            .cell(
              CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: rowIndex),
            )
            .value = TextCellValue(
          user.department,
        );

        sheet
            .cell(
              CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: rowIndex),
            )
            .value = TextCellValue(
          user.isPresent ? 'Present' : 'Absent',
        );

        sheet
            .cell(
              CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: rowIndex),
            )
            .value = TextCellValue(
          user.markedTime ?? '-',
        );
      }

      // Column widths
      sheet.setColumnWidth(0, 15);
      sheet.setColumnWidth(1, 30);
      sheet.setColumnWidth(2, 25);
      sheet.setColumnWidth(3, 15);
      sheet.setColumnWidth(4, 15);

      // Save file
      final directory = await _getExportDirectory();
      final now = DateTime.now();
      final dd = now.day.toString().padLeft(2, '0');
      final mmm = _monthAbbr(now.month);
      final yyyy = now.year.toString();
      final fileName = 'attendance_${dd}_${mmm}_$yyyy.xlsx';
      final filePath = '${directory.path}/$fileName';

      final fileBytes = excel.save();
      if (fileBytes == null) throw Exception('Failed to encode Excel data.');

      File(filePath)
        ..createSync(recursive: true)
        ..writeAsBytesSync(fileBytes);

      return filePath;
    } catch (e) {
      throw Exception('Failed to export attendance: $e');
    }
  }

  Future<Directory> _getExportDirectory() async {
    if (Platform.isAndroid) {
      // Try external storage Downloads
      try {
        final dir = Directory('/storage/emulated/0/Download');
        if (await dir.exists()) return dir;
      } catch (_) {}
    }
    // Fallback to app documents directory
    return getApplicationDocumentsDirectory();
  }

  String _monthAbbr(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }
}
