import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';

enum ScanResultType { success, alreadyMarked, notFound }

class ScanResultOverlay extends StatelessWidget {
  final ScanResultType type;
  final String? userName;
  final String? department;
  final String? markedTime;
  final String? scannedQr;
  final VoidCallback onScanNext;
  final VoidCallback? onViewList;

  const ScanResultOverlay({
    super.key,
    required this.type,
    this.userName,
    this.department,
    this.markedTime,
    this.scannedQr,
    required this.onScanNext,
    this.onViewList,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgDark,
        border: Border(top: BorderSide(color: _accentColor(), width: 2)),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),

          // Icon
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: _accentColor().withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(color: _accentColor().withOpacity(0.3)),
            ),
            child: Icon(_icon(), size: 38, color: _accentColor()),
          ),
          const SizedBox(height: 16),

          // Title
          Text(
            _title(),
            style: GoogleFonts.raleway(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),

          // Content
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: _buildContent(),
          ),
          const SizedBox(height: 28),

          // Buttons
          _buildButtons(context),
        ],
      ),
    );
  }

  Widget _buildContent() {
    switch (type) {
      case ScanResultType.success:
        return Column(
          children: [
            _infoRow(Icons.badge_rounded, userName ?? ''),
            const Divider(height: 16, color: AppColors.divider),
            _infoRow(Icons.corporate_fare_rounded, department ?? ''),
            const Divider(height: 16, color: AppColors.divider),
            _infoRow(Icons.access_time_rounded,
                'Checked in at: ${markedTime ?? ''}'),
          ],
        );
      case ScanResultType.alreadyMarked:
        return Column(
          children: [
            _infoRow(Icons.badge_rounded, userName ?? ''),
            const Divider(height: 16, color: AppColors.divider),
            _infoRow(
              Icons.access_time_rounded,
              'Already checked in at: ${markedTime ?? ''}',
            ),
          ],
        );
      case ScanResultType.notFound:
        return Column(
          children: [
            _infoRow(Icons.qr_code_rounded, 'ID: ${scannedQr ?? ''}'),
            const Divider(height: 16, color: AppColors.divider),
            _infoRow(
                Icons.error_outline_rounded, 'Personnel not found in system'),
          ],
        );
    }
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: AppColors.gold, size: 18),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            text,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              onScanNext();
            },
            icon: const Icon(
              Icons.qr_code_scanner_rounded,
              color: AppColors.gold,
            ),
            label: Text(
              'Scan Next',
              style: GoogleFonts.raleway(
                fontWeight: FontWeight.w700,
                color: AppColors.gold,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.borderGold, width: 1.5),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        if (type == ScanResultType.success && onViewList != null) ...[
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                onViewList!();
              },
              icon: const Icon(Icons.list_rounded, color: AppColors.bgDeep),
              label: Text(
                'Entry Log',
                style: GoogleFonts.raleway(
                  fontWeight: FontWeight.w800,
                  color: AppColors.bgDeep,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Color _accentColor() {
    switch (type) {
      case ScanResultType.success:
        return AppColors.success;
      case ScanResultType.alreadyMarked:
        return AppColors.warning;
      case ScanResultType.notFound:
        return AppColors.error;
    }
  }

  IconData _icon() {
    switch (type) {
      case ScanResultType.success:
        return Icons.how_to_reg_rounded;
      case ScanResultType.alreadyMarked:
        return Icons.group_add_rounded;
      case ScanResultType.notFound:
        return Icons.person_off_rounded;
    }
  }

  String _title() {
    switch (type) {
      case ScanResultType.success:
        return 'Check-In Success!';
      case ScanResultType.alreadyMarked:
        return 'Already Checked In';
      case ScanResultType.notFound:
        return 'Access Denied';
    }
  }
}
