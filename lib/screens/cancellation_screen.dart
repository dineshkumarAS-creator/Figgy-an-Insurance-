import 'package:flutter/material.dart';

class CancellationScreen extends StatefulWidget {
  const CancellationScreen({super.key});

  @override
  State<CancellationScreen> createState() => _CancellationScreenState();
}

class _CancellationScreenState extends State<CancellationScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  String? _selectedReason;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFDE6E4B),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            if (_currentStep > 0) {
              _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
            } else {
              Navigator.pop(context);
            }
          },
        ),
        title: const Text(
          'Cancel plan',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (i) => setState(() => _currentStep = i),
        children: [
          _buildStep1(),
          _buildStep2(),
        ],
      ),
    );
  }

  Widget _buildStep1() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Before you cancel warning box
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Before you cancel',
                  style: TextStyle(
                    color: Color(0xFF991B1B),
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Cancelling removes your income protection. If a disruption happens after cancellation, you will not receive any payout.',
                  style: TextStyle(
                    color: Color(0xFF991B1B),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                _buildWarningRow(Icons.close, 'No payout for future disruptions', isError: true),
                _buildWarningRow(Icons.close, '₹20/week premium stops - no refund for current week', isError: true),
                _buildWarningRow(Icons.check, 'Any approved pending claims will still be paid', isError: false),
              ],
            ),
          ),
          const SizedBox(height: 24),

          const Text(
            'WHY ARE YOU CANCELLING?',
            style: TextStyle(
              fontSize: 12,
              letterSpacing: 0.8,
              color: Colors.black54,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 16),
          _buildReasonOption('Premium too expensive'),
          const SizedBox(height: 12),
          _buildReasonOption('Not working in this area'),
          const SizedBox(height: 12),
          _buildReasonOption('Switching to ProShield'),
          const SizedBox(height: 12),
          _buildReasonOption('Other reason'),
          const SizedBox(height: 24),

          // Alternative Box
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Alternative: pause your plan',
                  style: TextStyle(
                    color: Color(0xFF166534),
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Pause for up to 4 weeks instead of cancelling. Your cover resumes automatically.',
                  style: TextStyle(
                    color: Color(0xFF166534),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF166534)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Pause instead', style: TextStyle(color: Color(0xFF166534))),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Actions
          _buildBottomButton('Continue to cancel', onPressed: () {
            _pageController.animateToPage(1, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
          }),
          const SizedBox(height: 12),
          _buildBottomButton('Keep my plan', onPressed: () => Navigator.pop(context)),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 40),
          Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              color: Color(0xFFFFF1F2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.warning_amber_rounded, color: Colors.black87, size: 40),
          ),
          const SizedBox(height: 24),
          const Text(
            'Confirm cancellation',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          const Text(
            'Smart Saver Plan will be cancelled immediately. Protection ends today, Apr 3.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.black54, height: 1.5),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                _buildConfirmRow('Plan', 'Smart Saver'),
                const Divider(height: 24),
                _buildConfirmRow('Pending claims', 'Still paid out ✓', isGreen: true),
                const Divider(height: 24),
                _buildConfirmRow('Current week refund', 'None', isRed: true),
              ],
            ),
          ),
          const Spacer(),
          _buildBottomButton('Yes, cancel my plan', onPressed: () {
            // Logic to actually cancel profile
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Plan cancelled successfully'))
            );
          }),
          const SizedBox(height: 12),
          _buildBottomButton('Go back', onPressed: () {
            _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
          }),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildWarningRow(IconData icon, String text, {required bool isError}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: isError ? const Color(0xFF991B1B) : const Color(0xFF166534)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isError ? Colors.black87 : const Color(0xFF166534),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReasonOption(String reason) {
    bool isSelected = _selectedReason == reason;
    return GestureDetector(
      onTap: () => setState(() => _selectedReason = reason),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300, width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade400, width: 2),
              ),
              child: isSelected ? Center(child: Container(width: 10, height: 10, decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle))) : null,
            ),
            const SizedBox(width: 12),
            Text(
              reason,
              style: const TextStyle(fontSize: 14, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfirmRow(String label, String value, {bool isGreen = false, bool isRed = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: Colors.black54)),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: isGreen ? const Color(0xFF166534) : (isRed ? const Color(0xFF991B1B) : Colors.black87),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomButton(String text, {required VoidCallback onPressed}) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          side: BorderSide(color: Colors.grey.shade300, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(
          text,
          style: const TextStyle(color: Colors.black87, fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
