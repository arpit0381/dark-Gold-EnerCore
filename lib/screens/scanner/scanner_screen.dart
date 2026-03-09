import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../services/database_service.dart';
import '../../widgets/scanner/scan_result_overlay.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen>
    with TickerProviderStateMixin {
  late MobileScannerController _controller;
  bool _isProcessing = false;
  int _scannedCount = 0;
  bool _torchEnabled = false;

  late AnimationController _scanLineController;
  late Animation<double> _scanLineAnimation;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
    );
    _scanLineController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _scanLineAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _scanLineController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scanLineController.dispose();
    super.dispose();
  }

  Future<void> _onBarcodeDetected(BarcodeCapture capture) async {
    if (_isProcessing) return;
    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final rawValue = barcodes.first.rawValue;
    if (rawValue == null || rawValue.isEmpty) return;

    setState(() => _isProcessing = true);
    await _controller.stop();

    try {
      final user = await DatabaseService.instance.getUserById(rawValue);

      if (!mounted) return;

      if (user == null) {
        // Not found
        await _showResultSheet(
          type: ScanResultType.notFound,
          scannedQr: rawValue,
        );
      } else if (user.isPresent) {
        // Already marked
        await _showResultSheet(
          type: ScanResultType.alreadyMarked,
          userName: user.name,
          markedTime: user.markedTime,
        );
      } else {
        // Mark present
        await DatabaseService.instance.markPresent(rawValue);
        final updated = await DatabaseService.instance.getUserById(rawValue);
        if (mounted) {
          setState(() => _scannedCount++);
          await _showResultSheet(
            type: ScanResultType.success,
            userName: updated?.name ?? user.name,
            department: updated?.department ?? user.department,
            markedTime: updated?.markedTime,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
        await Future.delayed(AppConstants.scannerResumeDelay);
        if (mounted) await _controller.start();
      }
    }
  }

  Future<void> _showResultSheet({
    required ScanResultType type,
    String? userName,
    String? department,
    String? markedTime,
    String? scannedQr,
  }) async {
    await showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => ScanResultOverlay(
        type: type,
        userName: userName,
        department: department,
        markedTime: markedTime,
        scannedQr: scannedQr,
        onScanNext: () {},
        onViewList: type == ScanResultType.success
            ? () =>
                Navigator.of(context).pushNamed(AppConstants.routeAttendance)
            : null,
      ),
    );
  }

  void _toggleTorch() {
    setState(() => _torchEnabled = !_torchEnabled);
    _controller.toggleTorch();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDeep,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.gold,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Check-In Scanner',
          style: GoogleFonts.raleway(
            color: AppColors.gold,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.gold.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.gold.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.how_to_reg_rounded,
                  color: AppColors.gold,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  'IN: $_scannedCount',
                  style: GoogleFonts.inter(
                    color: AppColors.gold,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // Camera
          MobileScanner(controller: _controller, onDetect: _onBarcodeDetected),

          // Overlay
          _buildScannerOverlay(),

          // Torch Button
          Positioned(
            bottom: 64,
            right: 24,
            child: GestureDetector(
              onTap: _toggleTorch,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: _torchEnabled
                      ? AppColors.gold
                      : AppColors.bgCard.withOpacity(0.8),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _torchEnabled
                        ? AppColors.goldLight
                        : AppColors.borderGold,
                    width: 1.5,
                  ),
                  boxShadow: _torchEnabled
                      ? [
                          BoxShadow(
                            color: AppColors.gold.withOpacity(0.4),
                            blurRadius: 12,
                            spreadRadius: 2,
                          )
                        ]
                      : [],
                ),
                child: Icon(
                  _torchEnabled ? Icons.flashlight_on : Icons.flashlight_off,
                  color: _torchEnabled ? AppColors.bgDeep : AppColors.gold,
                  size: 24,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScannerOverlay() {
    const scanSize = 260.0;
    const cornerSize = 32.0;
    const cornerThickness = 4.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final screenHeight = constraints.maxHeight;
        final boxLeft = (screenWidth - scanSize) / 2;
        final boxTop = (screenHeight - scanSize) / 2;

        return Stack(
          children: [
            // Dark overlay
            ColorFiltered(
              colorFilter: ColorFilter.mode(
                AppColors.bgDeep.withOpacity(0.85),
                BlendMode.srcOut,
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.black,
                      backgroundBlendMode: BlendMode.dstOut,
                    ),
                  ),
                  Positioned(
                    left: boxLeft,
                    top: boxTop,
                    child: Container(
                      width: scanSize,
                      height: scanSize,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Corner brackets
            Positioned(
              left: boxLeft,
              top: boxTop,
              child: _buildCorners(scanSize, cornerSize, cornerThickness),
            ),

            // Animated scan line
            Positioned(
              left: boxLeft + 12,
              right: screenWidth - boxLeft - scanSize + 12,
              top: boxTop + 12,
              child: AnimatedBuilder(
                animation: _scanLineAnimation,
                builder: (_, __) => Transform.translate(
                  offset: Offset(0, _scanLineAnimation.value * (scanSize - 24)),
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          AppColors.gold,
                          AppColors.goldLight,
                          AppColors.gold,
                          Colors.transparent,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(2),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.gold.withOpacity(0.6),
                          blurRadius: 12,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Helper text
            Positioned(
              bottom: screenHeight - boxTop - scanSize - 32,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  const Icon(Icons.qr_code_scanner_rounded,
                      color: AppColors.gold, size: 28),
                  const SizedBox(height: 12),
                  Text(
                    'Align Personnel ID within frame',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Scanning automatically upon detection',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCorners(double size, double cornerSize, double thickness) {
    const color = AppColors.gold;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          // Top-left
          Positioned(
            top: 0,
            left: 0,
            child: _corner(cornerSize, thickness, color, top: true, left: true),
          ),
          // Top-right
          Positioned(
            top: 0,
            right: 0,
            child: _corner(
              cornerSize,
              thickness,
              color,
              top: true,
              left: false,
            ),
          ),
          // Bottom-left
          Positioned(
            bottom: 0,
            left: 0,
            child: _corner(
              cornerSize,
              thickness,
              color,
              top: false,
              left: true,
            ),
          ),
          // Bottom-right
          Positioned(
            bottom: 0,
            right: 0,
            child: _corner(
              cornerSize,
              thickness,
              color,
              top: false,
              left: false,
            ),
          ),
        ],
      ),
    );
  }

  Widget _corner(
    double size,
    double thickness,
    Color color, {
    required bool top,
    required bool left,
  }) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CornerPainter(
          color: color,
          thickness: thickness,
          top: top,
          left: left,
        ),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  final Color color;
  final double thickness;
  final bool top;
  final bool left;

  _CornerPainter({
    required this.color,
    required this.thickness,
    required this.top,
    required this.left,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Add glow effect to stroke
    final paint = Paint()
      ..color = color
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final glowPaint = Paint()
      ..color = color.withOpacity(0.3)
      ..strokeWidth = thickness * 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final path = Path();
    if (top && left) {
      path.moveTo(0, size.height);
      path.lineTo(0, 0);
      path.lineTo(size.width, 0);
    } else if (top && !left) {
      path.moveTo(0, 0);
      path.lineTo(size.width, 0);
      path.lineTo(size.width, size.height);
    } else if (!top && left) {
      path.moveTo(0, 0);
      path.lineTo(0, size.height);
      path.lineTo(size.width, size.height);
    } else {
      path.moveTo(0, size.height);
      path.lineTo(size.width, size.height);
      path.lineTo(size.width, 0);
    }

    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CornerPainter old) =>
      old.color != color ||
      old.thickness != thickness ||
      old.top != top ||
      old.left != left;
}
