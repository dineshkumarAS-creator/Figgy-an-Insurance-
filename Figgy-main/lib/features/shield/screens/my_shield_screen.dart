import 'package:flutter/material.dart';
import '../widgets/timeline_feed.dart';
import '../widgets/alert_cards.dart';
import '../widgets/summary_card.dart';
import '../core/simulation_controller.dart'; // Just for the enum types

class MyShieldScreenContent extends StatelessWidget {
  const MyShieldScreenContent({super.key});

  @override
  Widget build(BuildContext context) {
    // HARDCODED RAIN EVENT FOR DEMO
    const d = DemoDisruption.rain;
    final meta = _disruptionMeta(d);
    
    return Container(
      color: const Color(0xFFFBFBF9), // Premium cream background
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 16),
            
            // White Theme Smart Plan Card
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE96A10).withOpacity(0.15), width: 1),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEA580C),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(color: const Color(0xFFEA580C).withOpacity(0.3), blurRadius: 4, offset: const Offset(0, 2)),
                              ],
                            ),
                            child: const Text('Smart Plan', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.2)),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0FDF4),
                              border: Border.all(color: const Color(0xFF16A34A).withOpacity(0.3), width: 1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text('active', style: TextStyle(color: Color(0xFF16A34A), fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text('₹20/week · Renews Apr 9', style: TextStyle(color: Colors.black54, fontSize: 13, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDE6D7).withOpacity(0.3),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.verified_user_outlined, color: Color(0xFFE96A10), size: 28),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "TODAY'S RIDES — APR 2",
                    style: TextStyle(color: Color(0xFF6B7280), letterSpacing: 1.2, fontWeight: FontWeight.w500, fontSize: 10),
                  ),
                  const SizedBox(height: 20),
                  
                  _buildRide(1, 'Ride 1', 'Anna Nagar -> Vadapalani · 9:10 AM', '+₹80'),
                  _buildRide(2, 'Ride 2', 'Koyambedu -> T Nagar · 10:05 AM', '+₹120'),
                  _buildRide(3, 'Ride 3', 'T Nagar -> Mylapore · 10:58 AM', '+₹100'),

                  const SizedBox(height: 16),
                  
                  // Static Disruption Events
                  TimelineItem(
                    icon: Icon(meta.icon, color: meta.accent, size: 16),
                    title: meta.headline, 
                    subtitle: '',
                    amount: '', time: '11:30 AM',
                    iconBg: const Color(0xFFE0F2FE),
                  ),
                  _wrapWithStem(
                    DisruptionAlertCard(
                      accent: meta.accent, 
                      areaLabel: meta.area,
                      body: meta.detail, 
                      duration: meta.duration,
                    ),
                  ),
                  
                  TimelineItem(
                    icon: const Icon(Icons.close, color: Color(0xFFEF4444), size: 14),
                    title: 'Ride 4 blocked', 
                    subtitle: 'Blocked due to rain · Income loss detected',
                    amount: '-₹300', time: '', 
                    amountColor: const Color(0xFFEF4444),
                    iconBg: const Color(0xFFFEE2E2),
                  ),
                  
                  const TimelineItem(
                    icon: Icon(Icons.shield_outlined, color: Color(0xFFE96A10), size: 16),
                    title: 'Claim auto-triggered', 
                    subtitle: '',
                    amount: '', time: '1:45 PM',
                    iconBg: Color(0xFFFEF3C7),
                  ),
                  
                  _wrapWithStem(const ClaimAlertCard(), isLast: true),
                ],
              ),
            ),
            SummaryCard(mode: d),
            const ManualFileButton(),
            const SizedBox(height: 60), 
          ],
        ),
      ),
    );
  }

  Widget _wrapWithStem(Widget child, {bool isLast = false}) {
    return IntrinsicSizeWrapper(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 48,
            child: Column(
              children: [
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1.5,
                      color: Colors.grey.withOpacity(0.2),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }

  Widget _buildRide(int step, String title, String sub, String amount) {
      return TimelineItem(
        icon: Text('R$step', style: const TextStyle(color: Color(0xFF16A34A), fontWeight: FontWeight.w800, fontSize: 11)),
        title: title, 
        subtitle: sub,
        amount: amount, 
        time: '',
        iconBg: const Color(0xFFF0FDF4),
      );
  }

  _DisruptionCopy _disruptionMeta(DemoDisruption d) {
    return _DisruptionCopy(
      icon: Icons.lightbulb_outline, accent: Colors.blue.shade600,
      headline: 'Heavy rain detected', sub: 'In your active zone',
      time: '11:30 AM', area: 'T Nagar',
      detail: 'Deliveries Slowing · orders dropped 80%', duration: '2 hrs 15 min',
      blockReason: 'Blocked due to rain · Income loss detected',
    );
  }
}

class IntrinsicSizeWrapper extends StatelessWidget {
  final Widget child;
  const IntrinsicSizeWrapper({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(child: child);
  }
}

class _DisruptionCopy {
  final IconData icon;
  final Color accent;
  final String headline;
  final String sub;
  final String time;
  final String area;
  final String detail;
  final String duration;
  final String blockReason;

  _DisruptionCopy({
    required this.icon, required this.accent, required this.headline, required this.sub,
    required this.time, required this.area, required this.detail, required this.duration,
    required this.blockReason,
  });
}
