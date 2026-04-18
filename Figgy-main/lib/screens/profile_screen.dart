// lib/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:figgy_app/theme/app_theme.dart';
import 'package:figgy_app/screens/main_wrapper.dart';
import 'package:figgy_app/screens/demand_screen.dart';
import 'package:figgy_app/screens/history_screen.dart';
import 'package:figgy_app/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _loading = true;
  String _error = '';
  Map<String, dynamic>? _data;
  String _workerId = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = ''; });
    try {
      final prefs  = await SharedPreferences.getInstance();
      _workerId    = prefs.getString('worker_id') ?? 'demo_user';
      final result = await ApiService().getProfile(_workerId);
      setState(() { _data = result; _loading = false; });
    } on ApiException catch (e) {
      setState(() { _error = e.message; _loading = false; });
    } catch (e) {
      setState(() { _error = 'Failed to load profile'; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_error.isNotEmpty) return Scaffold(body: Center(child: Text(_error)));

    final name       = _data?['name']       ?? 'Worker';
    final location   = _data?['location']   ?? '';
    final incomeType = _data?['incomeType']  ?? '';
    final stats      = (_data?['stats']      as Map?) ?? {};
    final wallet     = (_data?['wallet']     as Map?) ?? {};
    final activePlan = (_data?['activePlan'] as Map?);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(context),
      body: RefreshIndicator(
        onRefresh: _load,
        color: AppColors.brandPrimary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.standard),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                // ── Profile header ─────────────────────────────────────
                Row(children: [
                  CircleAvatar(radius: 26,
                    backgroundColor: AppColors.brandPrimary.withOpacity(0.15),
                    child: Text(name.isNotEmpty ? name[0] : 'W',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800,
                          color: AppColors.brandPrimary))),
                  const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(name, style: AppTypography.h3.copyWith(fontWeight: FontWeight.w800)),
                    Text('$location · $incomeType',
                        style: AppTypography.small.copyWith(color: AppColors.textSecondary)),
                  ])),
                  TextButton(onPressed: () {}, child: Text('Edit',
                      style: AppTypography.small.copyWith(color: AppColors.brandPrimary, fontWeight: FontWeight.w700))),
                ]),

                const SizedBox(height: AppSpacing.section),
                _buildSectionHeader("Today's Performance", showLive: true),
                const SizedBox(height: AppSpacing.standard),

                // ── Stats from API ─────────────────────────────────────
                _buildPerformanceCard(icon: Icons.payments_outlined,
                    iconBgColor: const Color(0xFFDCFCE7), iconColor: const Color(0xFF166534),
                    label: 'EARNINGS', value: '₹${stats['earnings'] ?? 0}'),
                const SizedBox(height: AppSpacing.small),
                _buildPerformanceCard(icon: Icons.access_time_rounded,
                    iconBgColor: const Color(0xFFDBEAFE), iconColor: const Color(0xFF1E40AF),
                    label: 'ACTIVE HOURS', value: '${stats['hours'] ?? 0} hrs'),
                const SizedBox(height: AppSpacing.small),
                _buildPerformanceCard(icon: Icons.inventory_2_outlined,
                    iconBgColor: const Color(0xFFFFEDD5), iconColor: const Color(0xFF9A3412),
                    label: 'DELIVERIES', value: '${stats['deliveries'] ?? 0}'),

                const SizedBox(height: AppSpacing.section),
                _buildSectionHeader("Quick Actions"),
                const SizedBox(height: AppSpacing.standard),
                _buildQuickActions(context, wallet, activePlan),

                // ── Active plan ────────────────────────────────────────
                if (activePlan != null) ...[
                  const SizedBox(height: AppSpacing.section),
                  _buildSectionHeader("Active Plan"),
                  const SizedBox(height: AppSpacing.standard),
                  _buildActivePlanCard(context, activePlan),
                ],

                const SizedBox(height: AppSpacing.section),
                _buildSectionHeader("Smart Insurance for You"),
                const SizedBox(height: AppSpacing.standard),
                _buildSmartSaverPlanCard(),
                const SizedBox(height: AppSpacing.section),
              ]),
            ),
            _buildDemandBanner(),
            const SizedBox(height: 48),
          ]),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.surface, elevation: 0,
      leading: Padding(padding: const EdgeInsets.all(12.0),
        child: ClipRRect(borderRadius: BorderRadius.circular(8),
          child: Container(color: AppColors.brandPrimary,
            child: const Icon(Icons.bolt, color: Colors.white, size: 20)))),
      title: Text('PROFILE', style: AppTypography.small.copyWith(
          fontWeight: FontWeight.w900, letterSpacing: 2.0, color: AppColors.textPrimary)),
      centerTitle: true,
      actions: [
        IconButton(icon: const Icon(Icons.refresh_rounded, color: AppColors.textPrimary), onPressed: _load),
        IconButton(icon: const Icon(Icons.notifications_none_rounded, color: AppColors.textPrimary), onPressed: () {}),
      ],
      bottom: PreferredSize(preferredSize: const Size.fromHeight(1),
        child: Container(color: AppColors.border, height: 1)),
    );
  }

  Widget _buildSectionHeader(String title, {bool showLive = false}) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(title, style: AppTypography.h3.copyWith(fontWeight: FontWeight.w700)),
      if (showLive) Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(color: AppColors.brandPrimary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12)),
        child: Text('LIVE', style: AppTypography.small.copyWith(
            color: AppColors.brandPrimary, fontWeight: FontWeight.w800, fontSize: 10))),
    ]);
  }

  Widget _buildPerformanceCard({required IconData icon, required Color iconBgColor,
      required Color iconColor, required String label, required String value}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withOpacity(0.4)), boxShadow: AppStyles.softShadow),
      child: Row(children: [
        Container(padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: iconBgColor, shape: BoxShape.circle),
          child: Icon(icon, color: iconColor, size: 20)),
        const SizedBox(width: 16),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: AppTypography.small.copyWith(
              fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          Text(value, style: AppTypography.h2.copyWith(fontWeight: FontWeight.w800)),
        ]),
      ]),
    );
  }

  Widget _buildQuickActions(BuildContext context, Map wallet, Map<String, dynamic>? activePlan) {
    return Column(children: [
      Row(children: [
        Expanded(child: _quickCard('💳', 'Wallet', '₹${wallet['balance'] ?? 0} available',
          () => Navigator.pushNamed(context, '/wallet'))),
        const SizedBox(width: 12),
        Expanded(child: _quickCard('📋', 'My policies',
          activePlan != null ? '1 active plan' : 'No active plan',
          () => Navigator.pushNamed(context, '/policies'))),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _quickCard('📝', 'Claims history',
          '${activePlan?['claims'] ?? 0} settled', () {})),
        const SizedBox(width: 12),
        Expanded(child: _quickCard('🔔', 'UPI settings',
          wallet['upi'] ?? 'Not set', () {})),
      ]),
    ]);
  }

  Widget _quickCard(String emoji, String title, String sub, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border), boxShadow: AppStyles.softShadow),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 8),
          Text(title, style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w700)),
          Text(sub, style: AppTypography.small.copyWith(color: AppColors.textSecondary, fontSize: 11)),
        ]),
      ),
    );
  }

  Widget _buildActivePlanCard(BuildContext context, Map<String, dynamic> plan) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.brandPrimary.withOpacity(0.4), width: 1.5),
        boxShadow: AppStyles.softShadow,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(plan['name'] ?? 'Active Plan',
              style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w800)),
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(20)),
            child: Text('Active', style: AppTypography.small.copyWith(
                color: const Color(0xFF166534), fontWeight: FontWeight.w700))),
        ]),
        const SizedBox(height: 6),
        Text('₹${plan['premium']}/week · Covers ₹408–₹600 · Renews Apr 9',
            style: AppTypography.small.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: OutlinedButton(
            onPressed: () => Navigator.pushNamed(context, '/policies'),
            style: OutlinedButton.styleFrom(side: BorderSide(color: AppColors.brandPrimary),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            child: Text('View details', style: AppTypography.small.copyWith(
                color: AppColors.brandPrimary, fontWeight: FontWeight.w700)))),
          const SizedBox(width: 10),
          Expanded(child: OutlinedButton(
            onPressed: () => Navigator.pushNamed(context, '/cancel-plan'),
            style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.grey),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            child: Text('Cancel plan', style: AppTypography.small.copyWith(
                color: AppColors.textSecondary, fontWeight: FontWeight.w700)))),
        ]),
      ]),
    );
  }

  Widget _buildSmartSaverPlanCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF97316).withOpacity(0.5), width: 1.5),
        boxShadow: AppStyles.softShadow),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('BEST PLAN FOR YOU', style: AppTypography.small.copyWith(
            fontSize: 10, fontWeight: FontWeight.w800)),
        Text('Smart Saver Plan', style: AppTypography.h1.copyWith(
            color: const Color(0xFFF97316), fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        Text('₹20/week · Coverage ₹400–₹600 during disruptions',
            style: AppTypography.bodySmall),
        const SizedBox(height: 16),
        SizedBox(width: double.infinity, height: 48,
          child: ElevatedButton(onPressed: () {},
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF97316),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            child: Text('Choose This Plan', style: AppTypography.bodyLarge.copyWith(
                color: Colors.white, fontWeight: FontWeight.w700)))),
      ]),
    );
  }

  Widget _buildDemandBanner() {
    return Container(
      width: double.infinity, margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(colors: [Color(0xFFF3F4F6), Color(0xFFE5E7EB)],
          begin: Alignment.topCenter, end: Alignment.bottomCenter)),
      child: Column(children: [
        const Icon(Icons.map, color: Color(0xFFF97316), size: 40),
        const SizedBox(height: 12),
        Text('High Demand in Indiranagar',
            style: AppTypography.h3.copyWith(fontWeight: FontWeight.w800)),
        Text('Head there to earn 1.5x surge', style: AppTypography.small),
      ]),
    );
  }
}