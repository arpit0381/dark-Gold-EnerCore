import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../models/user_model.dart';
import '../../services/database_service.dart';
import '../../widgets/attendance/attendance_tile.dart';
import '../../widgets/attendance/filter_chip_row.dart';
import '../../widgets/common/gradient_app_bar.dart';

class AttendanceListScreen extends StatefulWidget {
  const AttendanceListScreen({super.key});

  @override
  State<AttendanceListScreen> createState() => _AttendanceListScreenState();
}

class _AttendanceListScreenState extends State<AttendanceListScreen> {
  List<UserModel> _all = [];
  List<UserModel> _filtered = [];
  AttendanceFilter _filter = AttendanceFilter.all;
  String _query = '';
  bool _loading = true;
  bool _searchOpen = false;
  final _searchCtrl = TextEditingController();
  Map<String, int> _stats = {'total': 0, 'present': 0, 'absent': 0};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final users = await DatabaseService.instance.getAllUsers();
      final stats = await DatabaseService.instance.getStats();
      if (mounted) {
        setState(() {
          _all = users;
          _stats = stats;
          _loading = false;
        });
        _applyFilter();
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _applyFilter() {
    List<UserModel> result;
    switch (_filter) {
      case AttendanceFilter.all:
        result = List.from(_all);
        break;
      case AttendanceFilter.present:
        result = _all.where((u) => u.isPresent).toList();
        break;
      case AttendanceFilter.absent:
        result = _all.where((u) => !u.isPresent).toList();
        break;
    }
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      result = result
          .where((u) =>
              u.name.toLowerCase().contains(q) ||
              u.id.toLowerCase().contains(q) ||
              u.department.toLowerCase().contains(q))
          .toList();
    }
    setState(() => _filtered = result);
  }

  Future<void> _markPresent(UserModel user) async {
    final success = await DatabaseService.instance.markPresent(user.id);
    if (success && mounted) {
      _load();
      _showSnackBar('✓ ${user.name} checked in successfully');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message,
            style: GoogleFonts.inter(color: AppColors.textPrimary)),
        backgroundColor: AppColors.bgCard,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.borderGold),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: GradientAppBar(
        title: 'Entry Log',
        subtitle: '${_filtered.length} records',
        actions: [
          IconButton(
            icon: Icon(
              _searchOpen ? Icons.close_rounded : Icons.search_rounded,
              color: AppColors.gold,
            ),
            onPressed: () {
              setState(() {
                _searchOpen = !_searchOpen;
                if (!_searchOpen) {
                  _query = '';
                  _searchCtrl.clear();
                  _applyFilter();
                }
              });
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.gold,
        backgroundColor: AppColors.bgCard,
        onRefresh: _load,
        child: Column(
          children: [
            // Search bar
            if (_searchOpen)
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                color: AppColors.bgDark,
                child: TextField(
                  controller: _searchCtrl,
                  autofocus: true,
                  style: GoogleFonts.inter(
                      color: AppColors.textPrimary, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Search by name, ID, or department…',
                    hintStyle: GoogleFonts.inter(
                        color: AppColors.textHint, fontSize: 13),
                    prefixIcon: const Icon(Icons.search_rounded,
                        color: AppColors.gold, size: 20),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear,
                                color: AppColors.textHint, size: 18),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _query = '');
                              _applyFilter();
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.bgCard,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: AppColors.gold, width: 1.5),
                    ),
                  ),
                  onChanged: (v) {
                    setState(() => _query = v);
                    _applyFilter();
                  },
                ),
              ).animate().slideY(begin: -0.5, end: 0, duration: 200.ms),

            // Filter chips
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilterChipRow(
                selected: _filter,
                onChanged: (f) {
                  setState(() => _filter = f);
                  _applyFilter();
                },
                total: _stats['total'] ?? 0,
                present: _stats['present'] ?? 0,
                absent: _stats['absent'] ?? 0,
              ),
            ),

            // List
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.gold))
                  : _filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.inbox_rounded,
                                  color: AppColors.textHint, size: 48),
                              const SizedBox(height: 16),
                              Text('No records found',
                                  style: GoogleFonts.inter(
                                      color: AppColors.textSecondary,
                                      fontSize: 15)),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                          itemCount: _filtered.length,
                          itemBuilder: (_, i) => AttendanceTile(
                            user: _filtered[i],
                            index: i,
                            onMarkPresent: !_filtered[i].isPresent
                                ? () => _markPresent(_filtered[i])
                                : null,
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
