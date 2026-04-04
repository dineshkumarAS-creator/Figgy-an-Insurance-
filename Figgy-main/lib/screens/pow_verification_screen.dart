<<<<<<< HEAD
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart' hide Path;
import 'package:figgy_app/theme/app_theme.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:figgy_app/screens/main_wrapper.dart';
import 'package:figgy_app/screens/demand_screen.dart';
import 'package:figgy_app/screens/earnings_screen.dart';
import 'package:figgy_app/screens/radar_screen.dart';
import 'package:figgy_app/screens/insurance_screen.dart';
import 'package:figgy_app/screens/profile_screen.dart';
import 'package:figgy_app/screens/claim_processing_screen.dart';

class ProofOfWorkScreen extends StatelessWidget {
  const ProofOfWorkScreen({super.key});
=======
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:figgy_app/theme/app_theme.dart';
import 'package:figgy_app/routes.dart';
import 'package:figgy_app/screens/check_row_widget.dart';
import 'package:figgy_app/screens/progress_pill_widget.dart';

class ProofOfWorkScreen extends StatefulWidget {
  final String claimId;

  const ProofOfWorkScreen({super.key, required this.claimId});

  @override
  State<ProofOfWorkScreen> createState() => _ProofOfWorkScreenState();
}

class _ProofOfWorkScreenState extends State<ProofOfWorkScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _data;
  Map<String, dynamic>? _stats;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final host = Platform.isAndroid ? '10.0.2.2' : 'localhost';
      final res = await http.get(Uri.parse('http://$host:5000/api/claim/pow_status/${widget.claimId}'));
      if (res.statusCode == 200) {
        setState(() {
          _data = jsonDecode(res.body);
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }
>>>>>>> c1e1f2def721be1fc3d20f535bf225954df0a00f

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'VERIFICATION',
          style: AppTypography.small.copyWith(
            fontWeight: FontWeight.w900,
            letterSpacing: 2.0,
            color: AppColors.textPrimary,
          ),
        ),
<<<<<<< HEAD
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.brandPrimary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.bolt_rounded, color: AppColors.brandPrimary, size: 16),
                const SizedBox(width: 4),
                Text(
                  'AI SECURE',
                  style: AppTypography.small.copyWith(color: AppColors.brandPrimary, fontWeight: FontWeight.w900, fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final double hPadding = constraints.maxWidth > 600 ? constraints.maxWidth * 0.15 : 24.0;
          
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: hPadding, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Status Header
                _buildStatusHeader(),
                const SizedBox(height: 32),

                // 2. Activity Timeline
                _buildTimelineSection(),
                const SizedBox(height: 32),

                // 3. Anti-Spoofing Verification
                _buildAntiSpoofingSection(),
                const SizedBox(height: 32),

                // 4. Live Tracking
                _buildTrackingMap(),
                const SizedBox(height: 24),

                // 5. Metrics Row
                _buildMetricsRow(),
                const SizedBox(height: 32),

                // 6. Token Card
                _buildTokenCard(),
                const SizedBox(height: 48),

                // 7. Action Buttons
                _buildActionButtons(context),
                
                const SizedBox(height: 64),
              ],
            ),
          );
        },
      ),
    );
  }

=======
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.brandPrimary))
          : LayoutBuilder(
              builder: (context, constraints) {
                final double hPadding = constraints.maxWidth > 600 ? constraints.maxWidth * 0.15 : 24.0;
                
                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: hPadding, vertical: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    // Progress Bar Pill (Step 1)
                      const ProgressPillWidget(),
                      const SizedBox(height: 24),

                      // SECTION 1 — Status Header
                      _buildStatusHeader(),
                      const SizedBox(height: 32),

                      // SECTION 2 — Timeline
                      _buildTimelineSection(),
                      const SizedBox(height: 32),

                      // SECTION 3 — Security Checks
                      _buildAntiSpoofingSection(),
                      const SizedBox(height: 32),

                      // SECTION 4 — Verification Result (Risk Level)
                      _buildRiskSection(),
                      const SizedBox(height: 32),

                      // SECTION 5 — Bottom CTA
                      _buildActionButtons(context),
                      const SizedBox(height: 64),
                    ],
                  ),
                );
              },
            ),
    );
  }

  // ── SECTION 1: Status Banner ──────────────────────────────────────────────
>>>>>>> c1e1f2def721be1fc3d20f535bf225954df0a00f
  Widget _buildStatusHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
<<<<<<< HEAD
=======
        crossAxisAlignment: CrossAxisAlignment.start,
>>>>>>> c1e1f2def721be1fc3d20f535bf225954df0a00f
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(color: Color(0xFF34D399), shape: BoxShape.circle),
<<<<<<< HEAD
            child: const Icon(Icons.verified_rounded, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Activity Verified', style: AppTypography.h3.copyWith(color: const Color(0xFF065F46), fontWeight: FontWeight.w800)),
              Text('Fraud checks passed successfully', style: AppTypography.bodySmall.copyWith(color: const Color(0xFF047857), fontWeight: FontWeight.w600)),
            ],
=======
            child: const Icon(Icons.check_rounded, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your Activity is Verified',
                  style: AppTypography.h3.copyWith(color: const Color(0xFF065F46), fontWeight: FontWeight.bold, fontSize: 20),
                ),
                const SizedBox(height: 4),
                Text(
                  'We checked your work records. Everything looks good.',
                  style: AppTypography.bodySmall.copyWith(color: const Color(0xFF047857), fontWeight: FontWeight.w600, height: 1.4),
                ),
              ],
            ),
>>>>>>> c1e1f2def721be1fc3d20f535bf225954df0a00f
          ),
        ],
      ),
    );
  }

<<<<<<< HEAD
=======
  // ── SECTION 2: Timeline ───────────────────────────────────────────────────
>>>>>>> c1e1f2def721be1fc3d20f535bf225954df0a00f
  Widget _buildTimelineSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
<<<<<<< HEAD
        boxShadow: AppStyles.softShadow,
=======
>>>>>>> c1e1f2def721be1fc3d20f535bf225954df0a00f
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
<<<<<<< HEAD
          Text('WORKER ACTIVITY TIMELINE', style: AppTypography.small.copyWith(fontWeight: FontWeight.w800, color: AppColors.textMuted, fontSize: 10, letterSpacing: 0.5)),
          const SizedBox(height: 24),
          _buildTimelineNode('08:00 AM', 'Device Authenticated', true, false),
          _buildTimelineNode('08:15 AM - 01:00 PM', 'Active Route', false, false),
          _buildTimelineNode('01:05 PM', 'Data Integrity Validated', false, true),
=======
          Text('What we checked', style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
          const SizedBox(height: 24),
          _buildTimelineNode('08:00 AM', 'Your app was active', true, false),
          _buildTimelineNode('08:15 AM - 01:00 PM', 'You were on your delivery route', false, false),
          _buildTimelineNode('01:05 PM', 'Your location data checks out', false, true),
>>>>>>> c1e1f2def721be1fc3d20f535bf225954df0a00f
        ],
      ),
    );
  }

  Widget _buildTimelineNode(String time, String title, bool isFirst, bool isLast) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
<<<<<<< HEAD
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: AppColors.brandPrimary,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [BoxShadow(color: AppColors.brandPrimary.withOpacity(0.3), blurRadius: 4)],
=======
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: AppColors.brandPrimary,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.surface, width: 2),
>>>>>>> c1e1f2def721be1fc3d20f535bf225954df0a00f
              ),
            ),
            if (!isLast)
              Container(width: 2, height: 40, color: AppColors.border),
          ],
        ),
        const SizedBox(width: 20),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(time, style: AppTypography.small.copyWith(color: AppColors.brandPrimary, fontWeight: FontWeight.w800, fontSize: 10)),
<<<<<<< HEAD
            Text(title, style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w800, color: AppColors.textPrimary, fontSize: 16)),
=======
            const SizedBox(height: 2),
            Text(title, style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w700, color: AppColors.textSecondary, fontSize: 14)),
>>>>>>> c1e1f2def721be1fc3d20f535bf225954df0a00f
            if (!isLast) const SizedBox(height: 16),
          ],
        ),
      ],
    );
  }

<<<<<<< HEAD
=======
  // ── SECTION 3: Security Checks ────────────────────────────────────────────
>>>>>>> c1e1f2def721be1fc3d20f535bf225954df0a00f
  Widget _buildAntiSpoofingSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
<<<<<<< HEAD
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ANTI-SPOOFING VERIFICATION', style: AppTypography.small.copyWith(color: const Color(0xFF059669).withOpacity(0.6), fontWeight: FontWeight.w800, fontSize: 10)),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: Row(
              children: [
                const Icon(Icons.verified_user_rounded, color: Color(0xFF10B981), size: 24),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Authenticity Verified', style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                    Text('No GPS spoofing detected', style: AppTypography.small.copyWith(fontSize: 11)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildCheckRow('Movement Continuity', 'Natural movement detected'),
          _buildCheckRow('Road Validation', 'Matches real road paths'),
          _buildCheckRow('Time Pattern Check', 'No sudden jumps or teleportation'),
          _buildCheckRow('Sensor Validation', 'Motion sensors confirm activity'),
          const SizedBox(height: 24),
          Text('FRAUD RISK LEVEL', style: AppTypography.small.copyWith(color: const Color(0xFF10B981), fontWeight: FontWeight.w800, fontSize: 9)),
          const SizedBox(height: 12),
          _buildRiskGauge(),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFD1FAE5)),
              borderRadius: BorderRadius.circular(12),
              color: Colors.white,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('AI INSIGHT', style: AppTypography.small.copyWith(color: const Color(0xFF047857), fontWeight: FontWeight.w900, fontSize: 10)),
                const SizedBox(height: 8),
                Text(
                  'User movement and behavior patterns are consistent with real-world delivery activity. No spoofing anomalies detected.',
                  style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary, height: 1.5, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text('ELIGIBLE FOR INSTANT PAYOUT', style: AppTypography.small.copyWith(color: const Color(0xFF059669), fontWeight: FontWeight.w900, letterSpacing: 1.0)),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckRow(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              Text(subtitle, style: AppTypography.small.copyWith(fontSize: 10)),
            ],
          ),
          Text('VERIFIED', style: AppTypography.small.copyWith(color: const Color(0xFF10B981), fontWeight: FontWeight.w800, fontSize: 9, letterSpacing: 0.5)),
        ],
      ),
    );
  }

  Widget _buildRiskGauge() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(flex: 2, child: Container(height: 6, decoration: const BoxDecoration(color: Color(0xFF10B981), borderRadius: BorderRadius.horizontal(left: Radius.circular(3))))),
            const SizedBox(width: 2),
            Expanded(flex: 3, child: Container(height: 6, color: const Color(0xFFFDE68A))),
            const SizedBox(width: 2),
            Expanded(flex: 2, child: Container(height: 6, decoration: const BoxDecoration(color: Color(0xFFFCA5A5), borderRadius: BorderRadius.horizontal(right: Radius.circular(3))))),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('LOW', style: AppTypography.small.copyWith(fontSize: 9, fontWeight: FontWeight.w900, color: const Color(0xFF10B981))),
            Text('MEDIUM', style: AppTypography.small.copyWith(fontSize: 9, color: AppColors.textMuted)),
            Text('HIGH', style: AppTypography.small.copyWith(fontSize: 9, color: AppColors.textMuted)),
          ],
        ),
      ],
    );
  }

  Widget _buildTrackingMap() {
    final List<LatLng> routePoints = [
      const LatLng(13.0418, 80.2341), // Start
      const LatLng(13.0450, 80.2380),
      const LatLng(13.0480, 80.2350),
      const LatLng(13.0520, 80.2420),
      const LatLng(13.0550, 80.2450), // End
    ];

    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
=======
>>>>>>> c1e1f2def721be1fc3d20f535bf225954df0a00f
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
<<<<<<< HEAD
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Stack(
          children: [
            FlutterMap(
              options: MapOptions(
                initialCenter: const LatLng(13.0480, 80.2400),
                initialZoom: 14.0,
                interactionOptions: const InteractionOptions(flags: InteractiveFlag.all),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.figgy.app',
                ),
                PolylineLayer<Object>(
                  polylines: [
                    Polyline(
                      points: routePoints,
                      color: AppColors.brandPrimary,
                      strokeWidth: 4,
                      // In flutter_map 7.x, isDotted is no longer a direct property for all Polyline types, 
                      // or it might be renamed/replaced by dashPattern.
                      // Let's remove isDotted for now or replace with pattern if supported.
                    ),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: routePoints[1],
                      width: 40,
                      height: 40,
                      child: _buildMapBubble('81%'),
                    ),
                    Marker(
                      point: routePoints[4],
                      width: 40,
                      height: 40,
                      child: _buildMapBubble('94%'),
                    ),
                  ],
                ),
              ],
            ),
            Positioned(
              left: 12,
              top: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: AppStyles.softShadow,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.circle, color: Color(0xFF10B981), size: 10),
                    const SizedBox(width: 6),
                    Text('LIVE TRACKING', style: AppTypography.small.copyWith(fontWeight: FontWeight.w900, color: Colors.black, fontSize: 10)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapBubble(String text) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFFCA5A5),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4)],
      ),
      child: Center(
        child: Text(
          text,
          style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildMetricsRow() {
    return Row(
      children: [
        Expanded(child: _buildMetricItem('5', 'ACTIVE HOURS')),
        const SizedBox(width: 12),
        Expanded(child: _buildMetricItem('20', 'NORMAL DELIVERIES')),
        const SizedBox(width: 12),
        Expanded(child: _buildMetricItem('2', 'RAINDAY DELIVERIES')),
      ],
    );
  }

  Widget _buildMetricItem(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(value, style: AppTypography.h1.copyWith(color: AppColors.brandPrimary, fontWeight: FontWeight.w800, fontSize: 24)),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTypography.small.copyWith(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildTokenCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.brandPrimary,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.brandPrimary.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
      ),
=======
>>>>>>> c1e1f2def721be1fc3d20f535bf225954df0a00f
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
<<<<<<< HEAD
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('PROOF-OF-WORK TOKEN', style: AppTypography.small.copyWith(color: Colors.white.withOpacity(0.8), fontWeight: FontWeight.w800, letterSpacing: 0.5)),
              const Icon(Icons.lock_rounded, color: Colors.white, size: 20),
            ],
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              'FGY-7X92-A4',
              style: AppTypography.h1.copyWith(color: Colors.white, fontSize: 32, letterSpacing: 3.0, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.zero,
                side: const BorderSide(color: Colors.white),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text('REGENERATE TOKEN', style: AppTypography.small.copyWith(color: Colors.white, fontWeight: FontWeight.w800, letterSpacing: 1.0)),
            ),
          ),
=======
            children: [
              const Icon(Icons.lock_rounded, color: AppColors.textMuted, size: 16),
              const SizedBox(width: 8),
              Text('Security Checks', style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF10B981).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                const Icon(Icons.verified_user_rounded, color: Color(0xFF10B981), size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text('Everything looks genuine — no issues found', style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w800, color: const Color(0xFF047857))),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const CheckRowWidget(title: 'Natural movement pattern'),
          const CheckRowWidget(title: 'Route matches real roads'),
          const CheckRowWidget(title: 'Your timing made sense'),
          const CheckRowWidget(title: 'Phone sensors confirmed'),
>>>>>>> c1e1f2def721be1fc3d20f535bf225954df0a00f
        ],
      ),
    );
  }

<<<<<<< HEAD
=======
  // ── SECTION 4: Verification Result ────────────────────────────────────────
  Widget _buildRiskSection() {
    final String risk = _data?['risk_level'] ?? 'LOW';
    final bool instantEligible = _data?['eligible_for_instant_payout'] ?? true;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Verification Result', style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
          const SizedBox(height: 20),
          _buildRiskGauge(risk),
          const SizedBox(height: 24),
          if (instantEligible)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF10B981).withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ELIGIBLE FOR INSTANT PAYOUT', style: AppTypography.small.copyWith(color: const Color(0xFF065F46), fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                        const SizedBox(height: 2),
                        Text("Based on your activity today — we're ready to process your claim.", style: AppTypography.small.copyWith(color: const Color(0xFF047857), fontWeight: FontWeight.w600, fontSize: 10, height: 1.3)),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFF59E0B).withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.hourglass_empty_rounded, color: Color(0xFFD97706), size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text('An admin will review your claim shortly', style: AppTypography.bodySmall.copyWith(color: const Color(0xFF92400E), fontWeight: FontWeight.bold))),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRiskGauge(String currentRisk) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              flex: 1,
              child: Column(
                children: [
                  Container(height: 8, decoration: BoxDecoration(color: currentRisk == 'LOW' ? const Color(0xFF10B981) : AppColors.border, borderRadius: const BorderRadius.horizontal(left: Radius.circular(4)))),
                  const SizedBox(height: 6),
                  Text('LOW', style: AppTypography.small.copyWith(fontSize: 9, fontWeight: FontWeight.w900, color: currentRisk == 'LOW' ? const Color(0xFF10B981) : AppColors.textMuted)),
                  Text('Ready to pay', style: AppTypography.small.copyWith(fontSize: 8, color: AppColors.textMuted)),
                ],
              ),
            ),
            const SizedBox(width: 2),
            Expanded(
              flex: 1,
              child: Column(
                children: [
                  Container(height: 8, color: currentRisk == 'MEDIUM' ? const Color(0xFFFDE68A) : AppColors.border),
                  const SizedBox(height: 6),
                  Text('MEDIUM', style: AppTypography.small.copyWith(fontSize: 9, fontWeight: FontWeight.w900, color: currentRisk == 'MEDIUM' ? const Color(0xFFD97706) : AppColors.textMuted)),
                  Text('Quick check needed', style: AppTypography.small.copyWith(fontSize: 8, color: AppColors.textMuted, overflow: TextOverflow.ellipsis)),
                ],
              ),
            ),
            const SizedBox(width: 2),
            Expanded(
              flex: 1,
              child: Column(
                children: [
                  Container(height: 8, decoration: BoxDecoration(color: currentRisk == 'HIGH' ? const Color(0xFFEF4444) : AppColors.border, borderRadius: const BorderRadius.horizontal(right: Radius.circular(4)))),
                  const SizedBox(height: 6),
                  Text('HIGH', style: AppTypography.small.copyWith(fontSize: 9, fontWeight: FontWeight.w900, color: currentRisk == 'HIGH' ? const Color(0xFFEF4444) : AppColors.textMuted)),
                  Text('Admin review', style: AppTypography.small.copyWith(fontSize: 8, color: AppColors.textMuted)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── Action Buttons ────────────────────────────────────────────────────────
>>>>>>> c1e1f2def721be1fc3d20f535bf225954df0a00f
  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
<<<<<<< HEAD
          height: 52,
          child: ElevatedButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ClaimProcessingScreen())),
=======
          height: 54,
          child: ElevatedButton(
            onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.claimProcessing, arguments: ClaimProcessingArgs(claimId: widget.claimId)),
>>>>>>> c1e1f2def721be1fc3d20f535bf225954df0a00f
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandPrimary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
<<<<<<< HEAD
                Text('CONTINUE TO CLAIM PROCESSING', style: AppTypography.bodySmall.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                const SizedBox(width: 12),
                const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
=======
                Text('Continue to Payout', style: AppTypography.bodySmall.copyWith(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
>>>>>>> c1e1f2def721be1fc3d20f535bf225954df0a00f
              ],
            ),
          ),
        ),
<<<<<<< HEAD
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              backgroundColor: const Color(0xFFE5E7EB).withOpacity(0.5),
              foregroundColor: AppColors.textPrimary,
              side: BorderSide.none,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('BACK', style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
          ),
=======
        const SizedBox(height: 16),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Back', style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w600, decoration: TextDecoration.underline)),
>>>>>>> c1e1f2def721be1fc3d20f535bf225954df0a00f
        ),
      ],
    );
  }
<<<<<<< HEAD


}



=======
}
>>>>>>> c1e1f2def721be1fc3d20f535bf225954df0a00f
