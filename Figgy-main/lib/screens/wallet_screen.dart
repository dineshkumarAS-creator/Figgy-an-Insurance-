// lib/screens/wallet_screen.dart
import 'package:flutter/material.dart';
import 'package:figgy_app/theme/app_theme.dart';
import 'package:figgy_app/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});
  @override State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  bool   _loading    = true;
  String _workerId   = '';
  String _activeTab  = 'payout';   // payout | premium | pending

  double _balance = 0;
  String _upi     = '';
  List<Map<String, dynamic>> _transactions = [];

  final _upiController = TextEditingController();
  bool _upiEditing = false;

  @override
  void initState() {
    super.initState();
    _loadWallet();
  }

  @override
  void dispose() {
    _upiController.dispose();
    super.dispose();
  }

  Future<void> _loadWallet({String type = 'payout'}) async {
    setState(() => _loading = true);
    try {
      final prefs  = await SharedPreferences.getInstance();
      _workerId    = prefs.getString('worker_id') ?? 'demo_user';
      final result = await ApiService().getWallet(_workerId, type: type);
      setState(() {
        _balance      = (result['balance'] as num?)?.toDouble() ?? 0;
        _upi          = result['upi'] ?? '';
        _transactions = (result['transactions'] as List<dynamic>? ?? [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      _showSnack('Failed to load wallet: $e');
    }
  }

  Future<void> _withdraw() async {
    if (_balance <= 0) { _showSnack('No balance to withdraw'); return; }
    try {
      final result = await ApiService().withdrawWallet(_balance);
      _showSnack(result['message'] ?? 'Withdrawal successful');
      _loadWallet(type: _activeTab);
    } on ApiException catch (e) {
      _showSnack(e.message);
    }
  }

  Future<void> _updateUpi() async {
    final upi = _upiController.text.trim();
    if (upi.isEmpty) return;
    try {
      await ApiService().updateUpi(upi);
      setState(() { _upi = upi; _upiEditing = false; });
      _showSnack('UPI updated successfully');
    } on ApiException catch (e) {
      _showSnack(e.message);
    }
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));
  }

  void _switchTab(String type) {
    setState(() => _activeTab = type);
    _loadWallet(type: type);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface, elevation: 0, centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.brandDeepBlue, size: 20),
          onPressed: () => Navigator.pop(context)),
        title: Text('WALLET', style: AppTypography.small.copyWith(
            fontWeight: FontWeight.w900, letterSpacing: 2.0, color: AppColors.brandDeepBlue)),
        actions: [
          IconButton(onPressed: () => _loadWallet(type: _activeTab),
            icon: const Icon(Icons.refresh_rounded, color: AppColors.brandDeepBlue)),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColors.border.withOpacity(0.3), height: 1)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.brandPrimary))
          : RefreshIndicator(
              onRefresh: () => _loadWallet(type: _activeTab),
              color: AppColors.brandPrimary,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _buildBalanceCard(),
                  const SizedBox(height: 20),
                  _buildUpiRow(),
                  const SizedBox(height: 24),
                  _buildTabs(),
                  const SizedBox(height: 16),
                  Text('TRANSACTIONS', style: AppTypography.small.copyWith(
                      fontWeight: FontWeight.w800, letterSpacing: 1.5, color: AppColors.textSecondary)),
                  const SizedBox(height: 12),
                  if (_transactions.isEmpty) _buildEmptyState()
                  else ..._transactions.map(_buildTxTile),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _buildBalanceCard() {
<<<<<<< HEAD
=======
    final isPositive = _balance >= 0;
    final balanceColor = isPositive ? AppColors.success : AppColors.error;
    final sign = isPositive ? '' : '-';
    final display = '$sign₹${_balance.abs()}';

>>>>>>> d61184ab2b7c6787afa4d2a22a3af451dc3e6b7d
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppColors.brandPrimary,
        borderRadius: BorderRadius.circular(20), boxShadow: AppStyles.softShadow),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Total Balance', style: AppTypography.small.copyWith(
            color: Colors.white70, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Text('₹${_balance.toStringAsFixed(2)}',
            style: AppTypography.h1.copyWith(fontSize: 36, fontWeight: FontWeight.w900, color: Colors.white)),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(child: _actionBtn('Withdraw', Icons.arrow_upward_rounded, _withdraw)),
          const SizedBox(width: 12),
          Expanded(child: _actionBtn('Edit UPI', Icons.edit_rounded, () {
            _upiController.text = _upi;
            setState(() => _upiEditing = true);
            _showUpiDialog();
          })),
        ]),
      ]),
    );
  }

  Widget _actionBtn(String label, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12)),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Text(label, style: AppTypography.small.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
        ]),
      ),
    );
  }

  Widget _buildUpiRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border)),
      child: Row(children: [
        const Icon(Icons.account_balance_rounded, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 10),
        Expanded(child: Text('UPI: $_upi · verified ✓',
            style: AppTypography.small.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w600))),
      ]),
    );
  }

  void _showUpiDialog() {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Edit UPI ID'),
      content: TextField(controller: _upiController,
        decoration: const InputDecoration(hintText: 'yourname@upi')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () { Navigator.pop(context); _updateUpi(); },
          child: const Text('Save')),
      ],
    ));
  }

  Widget _buildTabs() {
    final tabs = [
      ('Payouts',       'payout'),
      ('Premiums paid', 'premium'),
      ('Pending',       'pending'),
    ];
    return Row(children: tabs.map((tab) {
      final active = _activeTab == tab.$2;
      return Expanded(child: GestureDetector(
        onTap: () => _switchTab(tab.$2),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? AppColors.brandPrimary : AppColors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: active ? AppColors.brandPrimary : AppColors.border),
          ),
          child: Text(tab.$1, textAlign: TextAlign.center,
            style: AppTypography.small.copyWith(
              color: active ? Colors.white : AppColors.textSecondary,
              fontWeight: active ? FontWeight.w800 : FontWeight.w600,
              fontSize: 11,
            )),
        ),
      ));
    }).toList());
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border)),
      child: Column(children: [
        const Icon(Icons.receipt_long_rounded, color: AppColors.brandPrimary, size: 44),
        const SizedBox(height: 16),
        Text('No transactions', style: AppTypography.h3.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text('Payouts and premiums will appear here.',
          textAlign: TextAlign.center,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
      ]),
    );
  }

  Widget _buildTxTile(Map<String, dynamic> tx) {
    final amount  = (tx['amount'] as num?)?.toDouble() ?? 0;
    final isCredit = amount >= 0;
    final color   = isCredit ? AppColors.success : AppColors.error;
    final amtStr  = isCredit ? '+₹${amount.abs()}' : '-₹${amount.abs()}';
    final type    = tx['type'] as String? ?? '';
    IconData icon;
    switch (type) {
      case 'premium': icon = Icons.shield_rounded;    break;
      case 'payout':  icon = Icons.payments_rounded;  break;
      default:        icon = Icons.receipt_long_rounded;
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border.withOpacity(0.3)), boxShadow: AppStyles.softShadow),
      child: Row(children: [
        Container(padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: color.withOpacity(0.10), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color, size: 20)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tx['reason'] ?? 'Transaction',
              style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(tx['date'] ?? '',
              style: AppTypography.small.copyWith(color: AppColors.textSecondary, fontSize: 11)),
        ])),
        Text(amtStr, style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w900, color: color)),
      ]),
    );
  }
}