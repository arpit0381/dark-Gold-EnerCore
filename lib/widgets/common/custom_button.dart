import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';

class CustomButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool isLoading;
  final List<Color>? gradientColors;
  final bool outlined;
  final double? width;
  final double height;

  const CustomButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.isLoading = false,
    this.gradientColors,
    this.outlined = false,
    this.width,
    this.height = 52,
  });

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null || isLoading;
    final colors = gradientColors ?? [AppColors.gold, AppColors.goldDark];

    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: outlined
          ? _buildOutlined(isDisabled)
          : _buildFilled(colors, isDisabled),
    );
  }

  Widget _buildFilled(List<Color> colors, bool isDisabled) {
    return AnimatedOpacity(
      opacity: isDisabled ? 0.5 : 1.0,
      duration: const Duration(milliseconds: 200),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: isDisabled ? null : onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: colors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: isDisabled
                  ? null
                  : [
                      BoxShadow(
                        color: AppColors.gold.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            child: Center(child: _buildContent(AppColors.bgDeep)),
          ),
        ),
      ),
    );
  }

  Widget _buildOutlined(bool isDisabled) {
    return AnimatedOpacity(
      opacity: isDisabled ? 0.5 : 1.0,
      duration: const Duration(milliseconds: 200),
      child: OutlinedButton.icon(
        onPressed: isDisabled ? null : onPressed,
        icon: icon != null
            ? Icon(icon, size: 20, color: AppColors.gold)
            : const SizedBox.shrink(),
        label: Text(
          label,
          style: GoogleFonts.raleway(
            fontWeight: FontWeight.w700,
            color: AppColors.gold,
            letterSpacing: 0.8,
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.borderGoldBright, width: 1.5),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _buildContent(Color textColor) {
    if (isLoading) {
      return SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          valueColor: AlwaysStoppedAnimation(textColor),
        ),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20, color: textColor),
          const SizedBox(width: 10),
        ],
        Text(
          label.toUpperCase(),
          style: GoogleFonts.raleway(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: textColor,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }
}
