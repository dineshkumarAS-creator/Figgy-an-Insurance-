import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../screens/wallet_screen.dart';
import '../../screens/my_policies_screen.dart';
import '../../widgets/figgy_logo.dart';
import '../../widgets/skeleton_loader.dart';

class ProfileScreen extends StatefulWidget {
  final bool focusUpi;
  const ProfileScreen({super.key, this.focusUpi = false});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isEditing = false;
  bool _isLoading = true;
  final TextEditingController _nameController = TextEditingController(text: 'Ravi Kumar');

  @override
  void initState() {
    super.initState();
    // Demo: Simulate short loading state
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: AppBar(
          backgroundColor: const Color(0xFFDE6E4B),
          elevation: 0,
          leading: const Padding(
            padding: EdgeInsets.only(left: 16.0),
            child: Center(
              child: FiggyLogo(
                size: 28,
                showText: false,
              ),
            ),
          ),
          leadingWidth: 64,
          title: Text(
            'Profile',
            style: GoogleFonts.outfit(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 18,
            ),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.mail_outline, color: Colors.white),
              onPressed: () {},
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Header
            Row(
              children: [
                Stack(
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAEEE8),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFDE6E4B).withOpacity(0.1), width: 2),
                      ),
                      child: const Center(
                        child: Text(
                          'R',
                          style: TextStyle(
                            color: Color(0xFF9E4B25),
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: GestureDetector(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Select photo from gallery'), duration: Duration(seconds: 1)),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDE6E4B),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(Icons.camera_alt, color: Colors.white, size: 14),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_isEditing)
                        TextField(
                          controller: _nameController,
                          autofocus: true,
                          style: GoogleFonts.outfit(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                          decoration: const InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(vertical: 4),
                            focusedBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFFDE6E4B)),
                            ),
                          ),
                        )
                      else
                        Text(
                          _nameController.text,
                          style: GoogleFonts.outfit(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Colors.black,
                          ),
                        ),
                      const SizedBox(height: 2),
                      Text(
                        'T Nagar · Medium income',
                        style: GoogleFonts.outfit(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_isEditing)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _nameController.text = 'Ravi Kumar';
                            _isEditing = false;
                          });
                        },
                        icon: const Icon(Icons.close, color: Colors.grey, size: 22),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() => _isEditing = false);
                        },
                        icon: const Icon(Icons.check, color: Colors.green, size: 22),
                      ),
                    ],
                  )
                else
                  TextButton(
                    onPressed: () {
                      setState(() => _isEditing = true);
                    },
                    child: Text(
                      'Edit',
                      style: GoogleFonts.outfit(
                        color: const Color(0xFFDE6E4B),
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 32),

            // Stats Row
            _isLoading 
              ? Row(
                  children: [
                    Expanded(child: SkeletonLoader(width: 100, height: 90, borderRadius: 20, baseColor: Colors.grey.shade100, highlightColor: Colors.grey.shade200)),
                    const SizedBox(width: 12),
                    Expanded(child: SkeletonLoader(width: 100, height: 90, borderRadius: 20, baseColor: Colors.grey.shade100, highlightColor: Colors.grey.shade200)),
                    const SizedBox(width: 12),
                    Expanded(child: SkeletonLoader(width: 100, height: 90, borderRadius: 20, baseColor: Colors.grey.shade100, highlightColor: Colors.grey.shade200)),
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: _buildStatItem('Earnings', '₹ 520')),
                    const SizedBox(width: 12),
                    Expanded(child: _buildStatItem('Hours', '5 hrs')),
                    const SizedBox(width: 12),
                    Expanded(child: _buildStatItem('Deliveries', '12')),
                  ],
                ),
            const SizedBox(height: 40),

            // Quick Access
            Text(
              'QUICK ACCESS',
              style: GoogleFonts.outfit(
                fontSize: 13,
                letterSpacing: 1.5,
                color: const Color(0xFFDE6E4B),
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 20),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.4,
              children: [
                _buildQuickAccessCard(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletScreen())),
                  iconBgColor: const Color(0xFFE6F5EA),
                  iconData: Icons.credit_card,
                  iconColor: const Color(0xFF2FA66A),
                  title: 'Wallet',
                  subtitle: '₹198 available',
                ),
                _buildQuickAccessCard(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyPoliciesScreen())),
                  iconBgColor: const Color(0xFFFFF0E6),
                  iconData: Icons.description,
                  iconColor: const Color(0xFFF4A261),
                  title: 'My policies',
                  subtitle: '1 active plan',
                ),
                _buildQuickAccessCard(
                  onTap: () {},
                  iconBgColor: const Color(0xFFEBF2FF),
                  iconData: Icons.history,
                  iconColor: const Color(0xFF4A90E2),
                  title: 'Claims history',
                  subtitle: '2 settled',
                ),
                _buildQuickAccessCard(
                  onTap: () {},
                  iconBgColor: const Color(0xFFF2EDFC),
                  iconData: Icons.account_balance_wallet,
                  iconColor: const Color(0xFF8B5CF6),
                  title: 'UPI settings',
                  subtitle: 'worker@upi',
                ),
              ],
            ),
            const SizedBox(height: 40),

            // Active Plan
            Text(
              'ACTIVE PLAN',
              style: GoogleFonts.outfit(
                fontSize: 13,
                letterSpacing: 1.5,
                color: const Color(0xFFDE6E4B),
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade100, width: 2),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Smart SaverPlan',
                            style: GoogleFonts.outfit(
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                              color: Colors.black,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE6F5EA),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Active',
                              style: GoogleFonts.outfit(
                                color: const Color(0xFF2FA66A),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '₹20/week · Covers ₹408–₹600 loss · Renews Apr 9',
                        style: GoogleFonts.outfit(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          _buildPremiumButton('View details', const Color(0xFFDE6E4B)),
                          const SizedBox(width: 12),
                          _buildPremiumButton('Cancel plan', Colors.transparent, textColor: Colors.grey.shade600, border: true),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 48),
            _isLoading 
              ? const SkeletonListTile() 
              : _buildSmartBenefitsSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 12,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAccessCard({
    VoidCallback? onTap,
    required Color iconBgColor,
    required IconData iconData,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade100, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(iconData, size: 22, color: iconColor),
            ),
            const Spacer(),
            Text(
              title,
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: GoogleFonts.outfit(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumButton(String text, Color bgColor, {Color? textColor, bool border = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: border ? Border.all(color: Colors.grey.shade300) : null,
      ),
      child: Text(
        text,
        style: GoogleFonts.outfit(
          color: textColor ?? Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildSmartBenefitsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Smart Benefits for You',
          style: GoogleFonts.outfit(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Government schemes tailored to your income',
          style: GoogleFonts.outfit(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 24),

        // Your Profile Summary Card
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.grey.shade100, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.person_outline, color: Color(0xFFDE6E4B), size: 22),
                  const SizedBox(width: 12),
                  Text(
                    'Your Profile',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Colors.grey.shade600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildProfileRow('Avg Daily Earnings:', '₹520'),
              const SizedBox(height: 10),
              _buildProfileRow('Income Category:', 'Medium', valueColor: Colors.blue.shade700),
              const SizedBox(height: 10),
              _buildProfileRow('Age Group:', '21-30'),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7F0),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline, color: Color(0xFFB45309), size: 18),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'You are eligible for low-cost financial protection and savings schemes',
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          color: const Color(0xFFB45309),
                          fontWeight: FontWeight.w600,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Benefit Cards
        _buildBenefitCard(
          icon: Icons.account_balance,
          badge: 'BEST FOR SAVINGS',
          badgeColor: Colors.blue.shade700,
          badgeBg: const Color(0xFFEFF6FF),
          title: 'Pradhan Mantri Jan Dhan Yojana',
          subtitle: 'Zero balance account, Direct benefit transfers, Easy savings access',
        ),
        const SizedBox(height: 16),
        _buildBenefitCard(
          icon: Icons.verified_user,
          badge: 'LOW COST PROTECTION',
          badgeColor: Colors.green.shade700,
          badgeBg: const Color(0xFFECFDF5),
          title: 'Pradhan Mantri Suraksha Bima Yojana',
          subtitle: '₹2 lakh accident coverage, ₹12/year premium',
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildProfileRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 15,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.outfit(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: valueColor ?? Colors.black,
          ),
        ),
      ],
    );
  }

  Widget _buildBenefitCard({
    required IconData icon,
    required String badge,
    required Color badgeColor,
    required Color badgeBg,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade100, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F6F1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: Colors.blue.shade800),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badge,
                  style: GoogleFonts.outfit(
                    color: badgeColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade600,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                'View Details',
                style: GoogleFonts.outfit(
                  color: const Color(0xFFDE6E4B),
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, size: 18, color: Color(0xFFDE6E4B)),
            ],
          ),
        ],
      ),
    );
  }
}
