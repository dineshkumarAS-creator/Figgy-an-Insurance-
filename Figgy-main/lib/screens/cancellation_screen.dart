// lib/screens/cancellation_screen.dart
import 'package:flutter/material.dart';
import 'package:figgy_app/theme/app_theme.dart';
import 'package:figgy_app/app/main_wrapper.dart';
import 'package:figgy_app/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CancellationScreen extends StatefulWidget {
  const CancellationScreen({super.key});
  @override State<CancellationScreen> createState() => _CancellationScreenState();
}

class _CancellationScreenState extends State<CancellationScreen>
    with SingleTickerProviderStateMixin {

  final PageController _pageController = PageController();
  int     _currentStep    = 0;
  String? _selectedReason;
  bool    _isLoading      = false;
  String  _errorMsg       = '';

  final List<String> _reasons = [
    'Taking a break / holiday',
    'Moving to another city',
    'Switching to different insurance',
    'Too expensive',
    'Others',
  ];

  late AnimationController _checkController;
  late Animation<double>   _checkAnimation;

  @override
  void initState() {
    super.initState();
    _checkController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _checkAnimation  = CurvedAnimation(parent: _checkController, curve: Curves.elasticOut);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _checkController.dispose();
    super.dispose();
  }

  String _getEndCycleDate() {
    final now = DateTime.now();
    int daysUntilSunday = DateTime.sunday - now.weekday;
    if (daysUntilSunday < 3) daysUntilSunday += 7;
    final end = now.add(Duration(days: daysUntilSunday));
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${months[end.month - 1]} ${end.day.toString().padLeft(2, '0')}, ${end.year}';
  }

  // ── REAL API CALL ────────────────────────────────────────────────────────
  Future<void> _handleCancellation() async {
    if (_selectedReason == null) return;
    setState(() { _isLoading = true; _errorMsg = ''; });

    try {
      await ApiService().cancelPolicy(_selectedReason!);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('policy_status', 'scheduled_cancel');

      if (mounted) {
        setState(() { _isLoading = false; _currentStep = 3; });
        _pageController.animateToPage(3,
          duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
        _checkController.forward();
      }
    } on ApiException catch (e) {
      setState(() { _isLoading = false; _errorMsg = e.message; });
    } catch (e) {
      setState(() { _isLoading = false; _errorMsg = 'Network error. Please try again.'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.close_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context)),
        title: Text('CANCEL POLICY', style: AppTypography.small.copyWith(
            letterSpacing: 2.0, fontWeight: FontWeight.w900, color: AppColors.textPrimary)),
        centerTitle: true,
      ),
      body: Column(children: [
        _buildProgressIndicator(),
        Expanded(child: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          onPageChanged: (i) => setState(() => _currentStep = i),
          children: [
            _buildReasonStep(),
            _buildWarningStep(),
            _buildConfirmationStep(),
            _buildSuccessStep(),
          ],
        )),
      ]),
    );
  }

  Widget _buildProgressIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(children: List.generate(4, (i) {
        final active = i <= _currentStep;
        return Expanded(child: Container(
          height: 4, margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: active ? AppColors.brandOrange : AppColors.border,
            borderRadius: BorderRadius.circular(2))));
      })),
    );
  }

  Widget _buildReasonStep() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Why are you cancelling?', style: AppTypography.h2.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text('Your feedback helps us improve.', style: AppTypography.bodySmall),
        const SizedBox(height: 24),
        Expanded(child: ListView.separated(
          itemCount: _reasons.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final selected = _selectedReason == _reasons[i];
            return InkWell(
              onTap: () => setState(() => _selectedReason = _reasons[i]),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: selected ? AppColors.brandOrangeSoft : AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: selected ? AppColors.brandOrange : AppColors.border, width: 2)),
                child: Row(children: [
                  Expanded(child: Text(_reasons[i], style: AppTypography.bodyMedium.copyWith(
                    fontWeight: selected ? FontWeight.w900 : FontWeight.w600,
                    color: selected ? AppColors.brandDeepBlue : AppColors.textPrimary))),
                  if (selected) const Icon(Icons.check_circle_rounded, color: AppColors.brandOrange),
                ]),
              ),
            );
          },
        )),
        const SizedBox(height: 12),
        SizedBox(width: double.infinity, height: 54,
          child: ElevatedButton(
            onPressed: _selectedReason == null ? null : () => _pageController.nextPage(
              duration: const Duration(milliseconds: 300), curve: Curves.easeInOut),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.brandDeepBlue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            child: const Text('CONTINUE', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.0)))),
      ]),
    );
  }

  Widget _buildWarningStep() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Before you cancel', style: AppTypography.h2.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: const Color(0xFFFFF0ED),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.brandOrange.withOpacity(0.3))),
          child: Column(children: [
            const Icon(Icons.info_outline_rounded, color: AppColors.brandOrange, size: 36),
            const SizedBox(height: 14),
            Text('Scheduled Cancellation',
              style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w900, color: AppColors.brandOrange)),
            const SizedBox(height: 10),
            Text('Your protection stays active until ${_getEndCycleDate()}.',
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall.copyWith(height: 1.6, fontWeight: FontWeight.w600)),
            const Divider(height: 28),
            const Text('✕  No payout for future disruptions',
              style: TextStyle(color: Color(0xFFC62828), fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            const Text('✕  No refund for current week',
              style: TextStyle(color: Color(0xFFC62828), fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            const Text('✓  Approved pending claims still paid',
              style: TextStyle(color: Color(0xFF388E3C), fontWeight: FontWeight.w700)),
          ]),
        ),
        const Spacer(),
        SizedBox(width: double.infinity, height: 54,
          child: ElevatedButton(
            onPressed: () => _pageController.nextPage(
              duration: const Duration(milliseconds: 300), curve: Curves.easeInOut),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.brandDeepBlue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            child: const Text('I UNDERSTAND', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.0)))),
      ]),
    );
  }

  Widget _buildConfirmationStep() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.warning_amber_rounded, color: AppColors.brandOrange, size: 64),
        const SizedBox(height: 24),
        Text('Confirm cancellation', style: AppTypography.h1.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        Text('Smart Saver Plan will be cancelled. Protection ends today.',
          textAlign: TextAlign.center, style: AppTypography.bodyMedium),
        const SizedBox(height: 24),

        // Summary card
        Container(
          width: double.infinity, padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border)),
          child: Column(children: [
            _summaryRow('Plan',               'Smart Saver'),
            _summaryRow('Pending claims',     'Still paid out ✓', valueColor: Colors.green),
            _summaryRow('Current week refund','None',              valueColor: Colors.red),
          ]),
        ),

        if (_errorMsg.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(_errorMsg, style: const TextStyle(color: Colors.red, fontSize: 13),
            textAlign: TextAlign.center),
        ],

        const SizedBox(height: 32),
        SizedBox(width: double.infinity, height: 54,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.brandPrimary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            child: const Text('KEEP PROTECTION', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.0)))),
        const SizedBox(height: 12),
        TextButton(
          onPressed: _isLoading ? null : _handleCancellation,
          child: _isLoading
              ? const SizedBox(width: 20, height: 20,
                  child: CircularProgressIndicator(color: Colors.red, strokeWidth: 2))
              : const Text('YES, CANCEL MY PLAN',
                  style: TextStyle(color: Colors.red, fontWeight: FontWeight.w900))),
      ]),
    );
  }

  Widget _summaryRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
        Text(value, style: AppTypography.bodySmall.copyWith(
          fontWeight: FontWeight.w700, color: valueColor ?? AppColors.textPrimary)),
      ]),
    );
  }

  Widget _buildSuccessStep() {
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      ScaleTransition(
        scale: _checkAnimation,
        child: Container(padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
          child: const Icon(Icons.check_rounded, color: Colors.white, size: 64))),
      const SizedBox(height: 32),
      Text('Scheduled for Cancellation', style: AppTypography.h2.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 16),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Text('Your policy remains active until ${_getEndCycleDate()}. You will not be charged next cycle.',
          textAlign: TextAlign.center,
          style: AppTypography.bodySmall.copyWith(height: 1.5))),
      const SizedBox(height: 48),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: SizedBox(width: double.infinity, height: 54,
          child: OutlinedButton(
            onPressed: () {
              MainWrapper.of(context)?.refreshState();
              Navigator.pop(context);
            },
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.brandDeepBlue, width: 1.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            child: const Text('DONE', style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.brandDeepBlue))))),
    ]);
  }
}