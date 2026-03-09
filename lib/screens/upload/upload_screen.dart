import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../models/user_model.dart';
import '../../services/database_service.dart';
import '../../services/excel_service.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/gradient_app_bar.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  String? _filePath;
  String? _fileName;
  int? _fileSize;
  List<UserModel> _preview = [];
  List<UserModel> _allUsers = [];
  bool _isReading = false;
  bool _isImporting = false;
  bool _imported = false;
  int _importedCount = 0;

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;
    setState(() {
      _filePath = file.path;
      _fileName = file.name;
      _fileSize = file.size;
      _preview = [];
      _allUsers = [];
      _imported = false;
      _isReading = true;
    });
    try {
      final path = file.path ?? '';
      List<UserModel> users;
      if (path.isNotEmpty) {
        users = await ExcelService.instance.readExcelFile(path);
      } else if (file.bytes != null) {
        users = ExcelService.instance.readExcelBytes(file.bytes!);
      } else {
        throw Exception('Cannot read file');
      }
      if (mounted) {
        setState(() {
          _allUsers = users;
          _preview = users.take(AppConstants.previewRowsLimit).toList();
          _isReading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isReading = false);
        _showSnackBar('Error reading file: $e', isError: true);
      }
    }
  }

  Future<void> _import() async {
    if (_allUsers.isEmpty) return;
    final existing = await DatabaseService.instance.getStats();
    if ((existing['total'] ?? 0) > 0 && mounted) {
      final confirm = await _showConfirmDialog();
      if (!confirm) return;
    }
    setState(() => _isImporting = true);
    try {
      await DatabaseService.instance.clearAllData();
      await DatabaseService.instance.insertMultipleUsers(_allUsers);
      if (mounted) {
        setState(() {
          _isImporting = false;
          _imported = true;
          _importedCount = _allUsers.length;
        });
        _showSnackBar('✓ $_importedCount ${AppConstants.msgImportSuccess}');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isImporting = false);
        _showSnackBar('Import failed: $e', isError: true);
      }
    }
  }

  Future<bool> _showConfirmDialog() async {
    return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            backgroundColor: AppColors.bgCard,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: AppColors.borderGold),
            ),
            title: Row(
              children: [
                const Icon(Icons.warning_amber_rounded,
                    color: AppColors.warning),
                const SizedBox(width: 10),
                Text('Replace Data',
                    style: GoogleFonts.raleway(
                        fontWeight: FontWeight.w700, color: AppColors.gold)),
              ],
            ),
            content: Text(
              AppConstants.msgClearDataWarning,
              style: GoogleFonts.inter(color: AppColors.textSecondary),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Cancel',
                    style: GoogleFonts.inter(color: AppColors.textSecondary)),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Replace'),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _showSnackBar(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor:
          isError ? AppColors.error.withOpacity(0.15) : AppColors.bgCard,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side:
            BorderSide(color: isError ? AppColors.error : AppColors.borderGold),
      ),
      margin: const EdgeInsets.all(16),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: const GradientAppBar(
        title: 'Import Personnel',
        subtitle: 'Upload Excel (.xlsx) roster',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Upload zone
            _buildUploadZone(),
            const SizedBox(height: 16),

            if (_isReading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(color: AppColors.gold),
                ),
              ),

            if (_preview.isNotEmpty && !_isReading) ...[
              _buildFileInfo(),
              const SizedBox(height: 16),
              _buildPreview(),
              const SizedBox(height: 20),
              CustomButton(
                label: 'Import ${_allUsers.length} Records',
                icon: Icons.upload_rounded,
                onPressed: _imported ? null : _import,
                isLoading: _isImporting,
              ),
            ],

            if (_imported) ...[
              const SizedBox(height: 16),
              _buildSuccessCard(),
            ],

            const SizedBox(height: 24),
            _buildFormatInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadZone() {
    return GestureDetector(
      onTap: _isReading || _isImporting ? null : _pickFile,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 40),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _filePath != null
                ? AppColors.borderGoldBright
                : AppColors.border,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                gradient: _filePath != null
                    ? AppColors.primaryGradient
                    : const LinearGradient(
                        colors: [AppColors.bgElevated, AppColors.bgCard]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                _filePath != null
                    ? Icons.description_rounded
                    : Icons.cloud_upload_rounded,
                color: _filePath != null ? AppColors.bgDeep : AppColors.gold,
                size: 32,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _filePath != null
                  ? _fileName ?? 'File selected'
                  : 'Tap to select Excel file',
              style: GoogleFonts.raleway(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color:
                    _filePath != null ? AppColors.gold : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _filePath != null
                  ? 'Tap to change file'
                  : 'Supported format: .xlsx',
              style: GoogleFonts.inter(
                  fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildFileInfo() {
    final kb = ((_fileSize ?? 0) / 1024).toStringAsFixed(1);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderGold),
      ),
      child: Row(
        children: [
          const Icon(Icons.table_chart_rounded,
              color: AppColors.gold, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_fileName ?? '',
                    style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary)),
                Text('$kb KB · ${_allUsers.length} records found',
                    style: GoogleFonts.inter(
                        fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.success.withOpacity(0.3)),
            ),
            child: Text('READY',
                style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.success,
                    letterSpacing: 0.8)),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms);
  }

  Widget _buildPreview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Preview',
                style: GoogleFonts.raleway(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.gold)),
            Text('Showing ${_preview.length} of ${_allUsers.length}',
                style:
                    GoogleFonts.inter(fontSize: 11, color: AppColors.textHint)),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              _previewRow('EMP ID', 'FULL NAME', 'DEPT', isHeader: true),
              ..._preview.map((u) => Column(children: [
                    const Divider(height: 1, color: AppColors.divider),
                    _previewRow(u.id, u.name, u.department),
                  ])),
            ],
          ),
        ),
      ],
    );
  }

  Widget _previewRow(String a, String b, String c, {bool isHeader = false}) {
    final style = isHeader
        ? GoogleFonts.inter(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: AppColors.gold,
            letterSpacing: 0.8)
        : GoogleFonts.inter(fontSize: 12, color: AppColors.textPrimary);
    return Container(
      color: isHeader ? AppColors.gold.withOpacity(0.05) : null,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          SizedBox(
              width: 80,
              child: Text(a, style: style, overflow: TextOverflow.ellipsis)),
          Expanded(
              child: Text(b, style: style, overflow: TextOverflow.ellipsis)),
          SizedBox(
              width: 90,
              child: Text(c,
                  style: style,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right)),
        ],
      ),
    );
  }

  Widget _buildSuccessCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.success.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.success.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_rounded,
                color: AppColors.success, size: 28),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Import Successful',
                  style: GoogleFonts.raleway(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.success)),
              Text('$_importedCount personnel records loaded',
                  style: GoogleFonts.inter(
                      fontSize: 12, color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    ).animate().scale(
        begin: const Offset(0.8, 0.8),
        duration: 300.ms,
        curve: Curves.elasticOut);
  }

  Widget _buildFormatInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline_rounded,
                  color: AppColors.gold, size: 16),
              const SizedBox(width: 8),
              Text('Excel Format Guide',
                  style: GoogleFonts.raleway(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.gold)),
            ],
          ),
          const SizedBox(height: 10),
          _formatRow('Column A', 'Employee ID (e.g. EMP001)'),
          _formatRow('Column B', 'Full Name'),
          _formatRow('Column C', 'Department'),
          const SizedBox(height: 8),
          Text(
            'Row 1 is treated as a header (skipped automatically)',
            style: GoogleFonts.inter(
                fontSize: 11,
                color: AppColors.textHint,
                fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Widget _formatRow(String col, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Container(
            width: 80,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.bgElevated,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppColors.borderGold),
            ),
            child: Text(col,
                style: GoogleFonts.inter(
                    fontSize: 11,
                    color: AppColors.gold,
                    fontWeight: FontWeight.w600)),
          ),
          const SizedBox(width: 10),
          Text(desc,
              style: GoogleFonts.inter(
                  fontSize: 12, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
