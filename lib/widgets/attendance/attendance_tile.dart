import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../models/user_model.dart';

class AttendanceTile extends StatelessWidget {
  final UserModel user;
  final int index;
  final VoidCallback? onMarkPresent;

  const AttendanceTile({
    super.key,
    required this.user,
    required this.index,
    this.onMarkPresent,
  });

  @override
  Widget build(BuildContext context) {
    return Slidable(
      key: ValueKey(user.id),
      endActionPane: !user.isPresent && onMarkPresent != null
          ? ActionPane(
              motion: const DrawerMotion(),
              extentRatio: 0.28,
              children: [
                SlidableAction(
                  onPressed: (_) => onMarkPresent?.call(),
                  backgroundColor: AppColors.success,
                  foregroundColor: Colors.white,
                  icon: Icons.login_rounded,
                  label: 'Check In',
                  borderRadius: const BorderRadius.horizontal(
                    right: Radius.circular(12),
                  ),
                ),
              ],
            )
          : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: user.isPresent
                ? AppColors.success.withOpacity(0.2)
                : AppColors.border,
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              // Avatar
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: user.isPresent
                      ? AppColors.primaryGradient
                      : const LinearGradient(
                          colors: [AppColors.bgElevated, AppColors.bgCard]),
                  borderRadius: BorderRadius.circular(10),
                  border: !user.isPresent
                      ? Border.all(color: AppColors.border)
                      : null,
                ),
                child: Center(
                  child: Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                    style: GoogleFonts.raleway(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: user.isPresent
                          ? AppColors.bgDeep
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.badge_outlined,
                            size: 11, color: AppColors.textHint),
                        const SizedBox(width: 4),
                        Text(
                          user.id,
                          style: GoogleFonts.inter(
                              fontSize: 11, color: AppColors.textHint),
                        ),
                        const SizedBox(width: 10),
                        const Icon(Icons.corporate_fare_rounded,
                            size: 11, color: AppColors.textHint),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            user.department,
                            style: GoogleFonts.inter(
                                fontSize: 11, color: AppColors.textSecondary),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Status
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: user.isPresent
                          ? AppColors.success.withOpacity(0.1)
                          : AppColors.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: user.isPresent
                            ? AppColors.success.withOpacity(0.3)
                            : AppColors.error.withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      user.isPresent ? 'IN' : 'PENDING',
                      style: GoogleFonts.inter(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: user.isPresent
                            ? AppColors.success
                            : AppColors.error,
                      ),
                    ),
                  ),
                  if (user.markedTime != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      user.markedTime!,
                      style: GoogleFonts.inter(
                          fontSize: 10, color: AppColors.textHint),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ).animate(delay: (index * 40).ms).fadeIn(duration: 300.ms),
    );
  }
}
