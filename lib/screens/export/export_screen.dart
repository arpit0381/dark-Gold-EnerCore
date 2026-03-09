import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../models/user_model.dart';
import '../../services/database_service.dart';
import '../../services/export_service.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/gradient_app_bar.dart';

class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  Map<String, int> _stats = {'total': 0, 'present': 0, 'absent': 0};
  List<UserModel> _users = [];
  bool _isLoading = true;
  bool _isExporting = false;
  String? _exportedFilePath;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final stats = await DatabaseService.instance.getStats();
      final users = await DatabaseService.instance.getAllUsers();
      if (mounted) {
        setState(() {
          _stats = stats;
          _users = users;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _exportAndShare() async {
    if (_users.isEmpty) {
      _showSnackBar(AppConstants.msgNoDataToExport, isError: true);
      return;
    }
    setState(() {
      _isExporting = true;
      _exportedFilePath = null;
    });
    try {
      final path = await ExportService.instance.exportAndShare(_users);
      if (mounted) {
        setState(() {
          _isExporting = false;
          _exportedFilePath = path;
        });
        _showSnackBar('✓ ${AppConstants.msgExportSuccess}');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isExporting = false);
        _showSnackBar('Export failed: $e', isError: true);
      }
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content:
          Text(message, style: GoogleFonts.inter(color: AppColors.textPrimary)),
      backgroundColor: AppColors.bgCard,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side:
            BorderSide(color: isError ? AppColors.error : AppColors.borderGold),
      ),
      margin: const EdgeInsets.all(16),
    ));
  }

  double get _attendancePct {
    if ((_stats['total'] ?? 0) == 0) return 0;
    return (_stats['present']! / _stats['total']!) * 100;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: const GradientAppBar(
        title: 'Export Report',
        subtitle: 'Generate entry report',
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.gold))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Summary
                  _buildSummary(),
                  const SizedBox(height: 16),

                  // Attendance rate
                  _buildAttendanceRate(),
                  const SizedBox(height: 16),

                  // Preview
                  if (_users.isNotEmpty) ...[
                    _buildPreview(),
                    const SizedBox(height: 20),
                  ],

                  // Export button
                  CustomButton(
                    label: 'Export & Share Report',
                    icon: Icons.share_rounded,
                    onPressed: (_users.isEmpty || _isExporting)
                        ? null
                        : _exportAndShare,
                    isLoading: _isExporting,
                  ),

                  // Saved path
                  if (_exportedFilePath != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.success.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppColors.success.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.save_alt_rounded,
                              color: AppColors.success, size: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _exportedFilePath!.split('/').last,
                              style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w500),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(duration: 300.ms),
                  ],

                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }

  Widget _buildSummary() {
    return Row(
      children: [
        _summaryCard(
            'Total', _stats['total'] ?? 0, Icons.badge_rounded, AppColors.gold),
        const SizedBox(width: 10),
        _summaryCard('Checked In', _stats['present'] ?? 0, Icons.login_rounded,
            AppColors.success),
        const SizedBox(width: 10),
        _summaryCard('Pending', _stats['absent'] ?? 0, Icons.pending_rounded,
            AppColors.error),
      ],
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _summaryCard(String label, int value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 8),
            Text('$value',
                style: GoogleFonts.raleway(
                    fontSize: 26, fontWeight: FontWeight.w800, color: color)),
            Text(label,
                style: GoogleFonts.inter(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                    letterSpacing: 0.3),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceRate() {
    final pct = _attendancePct;
    final color = pct >= 75
        ? AppColors.success
        : pct >= 50
            ? AppColors.warning
            : AppColors.error;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderGold),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Check-In Rate',
                  style: GoogleFonts.raleway(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary)),
              ShaderMask(
                shaderCallback: (b) => AppColors.goldShimmer.createShader(b),
                child: Text(
                  '${pct.toStringAsFixed(1)}%',
                  style: GoogleFonts.raleway(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: pct / 100),
              duration: const Duration(milliseconds: 1000),
              curve: Curves.easeOut,
              builder: (_, v, __) => LinearProgressIndicator(
                value: v,
                minHeight: 10,
                backgroundColor: AppColors.bgElevated,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${_stats['present']} checked in',
                  style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.success,
                      fontWeight: FontWeight.w500)),
              Text('${_stats['absent']} pending',
                  style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.error,
                      fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms, duration: 400.ms);
  }

  Widget _buildPreview() {
    final preview = _users.take(3).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Report Preview',
                style: GoogleFonts.raleway(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.gold)),
            Text('${_users.length} total rows',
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
              _previewRow('EMP ID', 'NAME', 'STATUS', isHeader: true),
              ...preview.map((u) => Column(children: [
                    const Divider(height: 1, color: AppColors.divider),
                    _previewRow(
                        u.id, u.name, u.isPresent ? 'CHECKED IN' : 'PENDING',
                        isPresent: u.isPresent),
                  ])),
              if (_users.length > 3) ...[
                const Divider(height: 1, color: AppColors.divider),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    '… and ${_users.length - 3} more rows',
                    style: GoogleFonts.inter(
                        fontSize: 11, color: AppColors.textHint),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ).animate().fadeIn(delay: 300.ms, duration: 400.ms);
  }

  Widget _previewRow(String a, String b, String c,
      {bool isHeader = false, bool? isPresent}) {
    final baseStyle = isHeader
        ? GoogleFonts.inter(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: AppColors.gold,
            letterSpacing: 0.8)
        : GoogleFonts.inter(fontSize: 12, color: AppColors.textPrimary);

    Color statusColor = AppColors.textSecondary;
    if (!isHeader && isPresent != null) {
      statusColor = isPresent ? AppColors.success : AppColors.error;
    }

    return Container(
      color: isHeader ? AppColors.gold.withOpacity(0.05) : null,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          SizedBox(
              width: 80,
              child:
                  Text(a, style: baseStyle, overflow: TextOverflow.ellipsis)),
          Expanded(
              child:
                  Text(b, style: baseStyle, overflow: TextOverflow.ellipsis)),
          Text(c,
              style: baseStyle.copyWith(
                  color: statusColor, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
