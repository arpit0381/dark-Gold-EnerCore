import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1500),
        lowerBound: 0.95,
        upperBound: 1.05)
      ..repeat(reverse: true);

    Future.delayed(AppConstants.splashDuration, () {
      if (mounted) {
        Navigator.pushReplacementNamed(context, AppConstants.routeHome);
      }
    });
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDeep,
      body: Stack(
        children: [
          // ── Radial glow background ────────────────────────────────────────
          Positioned.fill(
            child: CustomPaint(painter: _GlowPainter()),
          ),

          // ── Grid lines ───────────────────────────────────────────────────
          Positioned.fill(
            child: CustomPaint(painter: _GridPainter()),
          ),

          // ── Content ──────────────────────────────────────────────────────
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo ring
                ScaleTransition(
                  scale: _pulseCtrl,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: AppColors.gold.withOpacity(0.4), width: 1.5),
                      color: AppColors.bgCard,
                    ),
                    child: Center(
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.primaryGradient,
                        ),
                        child: const Icon(
                          Icons.bolt_rounded,
                          color: AppColors.bgDeep,
                          size: 44,
                        ),
                      ),
                    ),
                  ),
                )
                    .animate()
                    .scale(
                        begin: const Offset(0.5, 0.5),
                        duration: 600.ms,
                        curve: Curves.elasticOut)
                    .fadeIn(duration: 400.ms),

                const SizedBox(height: 32),

                // App name
                ShaderMask(
                  shaderCallback: (bounds) =>
                      AppColors.goldShimmer.createShader(bounds),
                  child: Text(
                    AppConstants.appName,
                    style: GoogleFonts.raleway(
                      fontSize: 42,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 6,
                    ),
                  ),
                )
                    .animate(delay: 300.ms)
                    .fadeIn(duration: 500.ms)
                    .slideY(begin: 0.3, end: 0),

                const SizedBox(height: 8),

                // Divider line with dots
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                        width: 40, height: 1, color: AppColors.borderGold),
                    const SizedBox(width: 8),
                    Container(
                        width: 4,
                        height: 4,
                        decoration: const BoxDecoration(
                            color: AppColors.gold, shape: BoxShape.circle)),
                    const SizedBox(width: 8),
                    Container(
                        width: 40, height: 1, color: AppColors.borderGold),
                  ],
                ).animate(delay: 500.ms).fadeIn(duration: 400.ms),

                const SizedBox(height: 12),

                // Tagline
                Text(
                  AppConstants.appTagline.toUpperCase(),
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    letterSpacing: 4,
                    fontWeight: FontWeight.w400,
                  ),
                ).animate(delay: 600.ms).fadeIn(duration: 400.ms),

                const SizedBox(height: 60),

                // Company name
                Text(
                  AppConstants.appCompany,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.textHint,
                    letterSpacing: 1,
                  ),
                ).animate(delay: 700.ms).fadeIn(duration: 400.ms),

                const SizedBox(height: 20),

                // Loading bar
                SizedBox(
                  width: 160,
                  child: LinearProgressIndicator(
                    backgroundColor: AppColors.borderGold,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(AppColors.gold),
                    minHeight: 2,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ).animate(delay: 800.ms).fadeIn(duration: 400.ms),
              ],
            ),
          ),

          // Version tag
          Positioned(
            bottom: 32,
            left: 0,
            right: 0,
            child: Text(
              'v${AppConstants.appVersion}',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 11,
                color: AppColors.textHint,
                letterSpacing: 2,
              ),
            ).animate(delay: 900.ms).fadeIn(duration: 400.ms),
          ),
        ],
      ),
    );
  }
}

// ── Custom painters ──────────────────────────────────────────────────────────

class _GlowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.gold.withOpacity(0.08),
          Colors.transparent,
        ],
        radius: 0.6,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.gold.withOpacity(0.03)
      ..strokeWidth = 1;
    const step = 40.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
