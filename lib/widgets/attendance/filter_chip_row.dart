import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';

enum AttendanceFilter { all, present, absent }

class FilterChipRow extends StatelessWidget {
  final AttendanceFilter selected;
  final ValueChanged<AttendanceFilter> onChanged;
  final int total;
  final int present;
  final int absent;

  const FilterChipRow({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.total,
    required this.present,
    required this.absent,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _chip(AttendanceFilter.all, 'ALL', total, AppColors.gold),
        const SizedBox(width: 8),
        _chip(
            AttendanceFilter.present, 'CHECKED IN', present, AppColors.success),
        const SizedBox(width: 8),
        _chip(AttendanceFilter.absent, 'PENDING', absent, AppColors.error),
      ],
    );
  }

  Widget _chip(AttendanceFilter f, String label, int count, Color accent) {
    final isSelected = selected == f;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(f),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? accent.withOpacity(0.12) : AppColors.bgCard,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? accent.withOpacity(0.5) : AppColors.border,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Text(
                '$count',
                style: GoogleFonts.raleway(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: isSelected ? accent : AppColors.textSecondary,
                ),
              ),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? accent : AppColors.textHint,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
