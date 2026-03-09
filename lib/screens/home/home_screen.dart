import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../models/user_model.dart';
import '../../services/database_service.dart';
import '../../widgets/common/stat_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, int> _stats = {'total': 0, 'present': 0, 'absent': 0};
  List<UserModel> _recent = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final stats = await DatabaseService.instance.getStats();
      final present = await DatabaseService.instance.getPresentUsers();
      if (mounted) {
        setState(() {
          _stats = stats;
          _recent = present.take(AppConstants.recentScansLimit).toList();
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: RefreshIndicator(
        color: AppColors.gold,
        backgroundColor: AppColors.bgCard,
        onRefresh: _load,
        child: CustomScrollView(
          slivers: [
            _buildSliverAppBar(),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildStats(),
                  const SizedBox(height: 24),
                  _buildSectionLabel('QUICK ACCESS'),
                  const SizedBox(height: 12),
                  _buildActionGrid(),
                  const SizedBox(height: 24),
                  _buildSectionLabel('RECENT CHECK-INS'),
                  const SizedBox(height: 12),
                  _buildRecentList(),
                  const SizedBox(height: 32),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSliverAppBar() {
    final now = DateTime.now();
    final hour = now.hour;
    final greeting = hour < 12
        ? 'Good Morning'
        : hour < 17
            ? 'Good Afternoon'
            : 'Good Evening';

    return SliverAppBar(
      expandedHeight: 160,
      pinned: true,
      backgroundColor: AppColors.bgDark,
      surfaceTintColor: Colors.transparent,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppColors.borderGold),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(color: AppColors.bgDark),
          child: Stack(
            children: [
              // glow
              Positioned(
                top: -40,
                right: -40,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.gold.withOpacity(0.08),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 56, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.primaryGradient,
                          ),
                          child: const Icon(Icons.bolt_rounded,
                              color: AppColors.bgDeep, size: 24),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              greeting,
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                                letterSpacing: 0.5,
                              ),
                            ),
                            ShaderMask(
                              shaderCallback: (b) =>
                                  AppColors.goldShimmer.createShader(b),
                              child: Text(
                                AppConstants.appName,
                                style: GoogleFonts.raleway(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        _buildDateChip(),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppConstants.appTagline.toUpperCase(),
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color: AppColors.textHint,
                        letterSpacing: 3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateChip() {
    final now = DateTime.now();
    final months = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC'
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderGold),
      ),
      child: Text(
        '${now.day} ${months[now.month - 1]} ${now.year}',
        style: GoogleFonts.inter(
          fontSize: 11,
          color: AppColors.gold,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildStats() {
    return Row(
      children: [
        StatCard(
          value: _stats['total'] ?? 0,
          label: 'Total Personnel',
          icon: Icons.badge_rounded,
          color: AppColors.gold,
          animationDelay: 100.ms,
        ),
        const SizedBox(width: 10),
        StatCard(
          value: _stats['present'] ?? 0,
          label: 'Checked In',
          icon: Icons.login_rounded,
          color: AppColors.success,
          animationDelay: 200.ms,
        ),
        const SizedBox(width: 10),
        StatCard(
          value: _stats['absent'] ?? 0,
          label: 'Pending',
          icon: Icons.logout_rounded,
          color: AppColors.error,
          animationDelay: 300.ms,
        ),
      ],
    );
  }

  Widget _buildSectionLabel(String label) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 14,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }

  Widget _buildActionGrid() {
    final actions = [
      _ActionItem(
        label: 'Import Personnel',
        subtitle: 'Upload Excel file',
        icon: Icons.upload_file_rounded,
        route: AppConstants.routeUpload,
        gradient: [const Color(0xFFD4AF37), const Color(0xFF8B6914)],
      ),
      _ActionItem(
        label: 'QR Scan',
        subtitle: 'Record check-in',
        icon: Icons.qr_code_scanner_rounded,
        route: AppConstants.routeScanner,
        gradient: [const Color(0xFF1A1A2E), const Color(0xFF16213E)],
        borderColor: AppColors.gold,
      ),
      _ActionItem(
        label: 'Entry Log',
        subtitle: 'View all records',
        icon: Icons.list_alt_rounded,
        route: AppConstants.routeAttendance,
        gradient: [const Color(0xFF1A1A1A), const Color(0xFF222222)],
        borderColor: AppColors.success,
        accentColor: AppColors.success,
      ),
      _ActionItem(
        label: 'Export Report',
        subtitle: 'Generate & share',
        icon: Icons.assessment_rounded,
        route: AppConstants.routeExport,
        gradient: [const Color(0xFF1A1A1A), const Color(0xFF222222)],
        borderColor: AppColors.info,
        accentColor: AppColors.info,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.4,
      ),
      itemCount: actions.length,
      itemBuilder: (ctx, i) => _ActionCard(item: actions[i], index: i)
          .animate(delay: (i * 80).ms)
          .fadeIn(duration: 350.ms)
          .slideY(begin: 0.2, end: 0),
    );
  }

  Widget _buildRecentList() {
    if (_loading) {
      return Shimmer.fromColors(
        baseColor: AppColors.bgCard,
        highlightColor: AppColors.bgElevated,
        child: Column(
          children: List.generate(
            3,
            (_) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      );
    }

    if (_recent.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Icon(Icons.inbox_rounded, color: AppColors.textHint, size: 40),
            const SizedBox(height: 12),
            Text(
              'No check-ins recorded yet',
              style: GoogleFonts.inter(
                  color: AppColors.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              'Scan a QR code to begin',
              style: GoogleFonts.inter(color: AppColors.textHint, fontSize: 12),
            ),
          ],
        ),
      );
    }

    return Column(
      children: _recent.asMap().entries.map((e) {
        final user = e.value;
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderGold, width: 0.5),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                    style: GoogleFonts.raleway(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.bgDeep,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name,
                        style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary)),
                    Text(user.department,
                        style: GoogleFonts.inter(
                            fontSize: 11, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(6),
                      border:
                          Border.all(color: AppColors.success.withOpacity(0.3)),
                    ),
                    child: Text(
                      'CHECKED IN',
                      style: GoogleFonts.inter(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: AppColors.success,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  if (user.markedTime != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      user.markedTime!,
                      style: GoogleFonts.inter(
                          fontSize: 11, color: AppColors.textHint),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ).animate(delay: (e.key * 80).ms).fadeIn(duration: 300.ms);
      }).toList(),
    );
  }
}

// ── Action item data ─────────────────────────────────────────────────────────

class _ActionItem {
  final String label;
  final String subtitle;
  final IconData icon;
  final String route;
  final List<Color> gradient;
  final Color? borderColor;
  final Color? accentColor;

  const _ActionItem({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.route,
    required this.gradient,
    this.borderColor,
    this.accentColor,
  });
}

class _ActionCard extends StatelessWidget {
  final _ActionItem item;
  final int index;

  const _ActionCard({required this.item, required this.index});

  @override
  Widget build(BuildContext context) {
    final accent = item.accentColor ?? AppColors.gold;
    final isPrimary = index == 0;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, item.route),
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: item.gradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: (item.borderColor ?? AppColors.gold).withOpacity(0.4),
              width: 1,
            ),
            boxShadow: isPrimary
                ? [
                    BoxShadow(
                      color: AppColors.gold.withOpacity(0.2),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isPrimary
                        ? AppColors.bgDeep.withOpacity(0.3)
                        : accent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    item.icon,
                    color: isPrimary ? AppColors.bgDeep : accent,
                    size: 22,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.label,
                      style: GoogleFonts.raleway(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isPrimary
                            ? AppColors.bgDeep
                            : AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      item.subtitle,
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color: isPrimary
                            ? AppColors.bgDeep.withOpacity(0.6)
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
