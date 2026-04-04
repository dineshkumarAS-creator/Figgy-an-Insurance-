import 'dart:math' as math;
import 'dart:async';
import 'package:figgy_app/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:figgy_app/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:figgy_app/services/api_service.dart';
import 'package:figgy_app/widgets/figgy_logo.dart';

class RadarScreen extends StatefulWidget {
  const RadarScreen({super.key});

  @override
  State<RadarScreen> createState() => _RadarScreenState();
}

class _RadarScreenState extends State<RadarScreen> {
  int _selectedTab = 0;
  final _apiService = ApiService();
  bool _isLoading = true;
  bool _isForecastLoading = true;
  bool _isAlertsLoading = true;
  bool _isRadarForecastLoading = true;
  Map<String, dynamic>? _radarData;
  Map<String, dynamic>? _forecastData;
  Map<String, dynamic>? _alertData;
  Map<String, dynamic>? _radarForecastData;
  Timer? _pollingTimer;
  Timer? _forecastTimer;
  Timer? _alertsTimer;
  Timer? _radarForecastTimer;
  StreamSubscription? _notificationSub;
  int _previousEarned = 0;
  int _currentEarned = 0;

  @override
  void initState() {
    super.initState();
    _loadInitialState();

    // FCM Refresh Trigger: Re-fetch layout/earnings immediately when claim state changes
    _notificationSub = NotificationService().dataStream.listen((data) {
      if (data['action'] == 'refresh_earnings_forecast') {
        debugPrint(
          '[RadarScreen] FCM Trigger: action=refresh_earnings_forecast',
        );
        _fetchForecastData();
        _fetchRadarData();
      }
    });
  }

  Future<void> _loadInitialState() async {
    await Future.wait([_fetchRadarData(), _fetchForecastData()]);
  }

  Future<void> _fetchForecastData() async {
    final prefs = await SharedPreferences.getInstance();
    final workerId = prefs.getString('worker_id') ?? 'DEMO_WORKER';
    try {
      final data = await _apiService.getEarningsForecast(workerId);
      if (mounted) {
        setState(() {
          _forecastData = data;
          _isForecastLoading = false;

          if (data['earned_today_inr'] != null) {
            _previousEarned = _currentEarned;
            _currentEarned = (data['earned_today_inr'] as num).toInt();
          }
        });
        final pollInterval = data['poll_interval_sec'] as int? ?? 300;
        _forecastTimer?.cancel();
        _forecastTimer = Timer(
          Duration(seconds: pollInterval),
          _fetchForecastData,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isForecastLoading = false;
        });
      }
    }
  }

  Future<void> _fetchRadarAlerts() async {
    final prefs = await SharedPreferences.getInstance();
    final workerId = prefs.getString('worker_id') ?? 'DEMO_WORKER';
    final workerZone = _radarData?['worker_zone'] as String?;
    if (workerZone == null || workerZone.isEmpty) return;

    try {
      final data = await _apiService.getRadarAlerts(
        workerId: workerId,
        workerZone: workerZone,
      );

      if (mounted) {
        setState(() {
          _alertData = data;
          _isAlertsLoading = false;
        });

        final pollInterval = data['poll_interval_sec'] as int? ?? 60;
        _alertsTimer?.cancel();
        _alertsTimer = Timer(
          Duration(seconds: pollInterval),
          _fetchRadarAlerts,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isAlertsLoading = false;
        });
      }
    }
  }

  Future<void> _fetchRadarForecast() async {
    final prefs = await SharedPreferences.getInstance();
    final workerId = prefs.getString('worker_id') ?? 'DEMO_WORKER';
    final workerZone = _radarData?['worker_zone'] as String?;
    if (workerZone == null || workerZone.isEmpty) return;

    try {
      final data = await _apiService.getRadarForecast(
        workerId: workerId,
        workerZone: workerZone,
        hours: 4,
      );

      if (mounted) {
        setState(() {
          _radarForecastData = data;
          _isRadarForecastLoading = false;
        });

        final pollInterval = 300; // 5 minutes
        _radarForecastTimer?.cancel();
        _radarForecastTimer = Timer(
          Duration(seconds: pollInterval),
          _fetchRadarForecast,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isRadarForecastLoading = false;
        });
      }
    }
  }

  Future<void> _fetchRadarData() async {
    final prefs = await SharedPreferences.getInstance();
    final workerId = prefs.getString('worker_id') ?? 'DEMO_WORKER';

    try {
      final data = await _apiService.getRadarZones(
        workerId: workerId,
        lat: 13.0827,
        lng: 80.2707,
      );
      if (mounted) {
        setState(() {
          _radarData = data;
          _isLoading = false;
        });

        final pollInterval = data['poll_interval_sec'] as int? ?? 60;
        _pollingTimer?.cancel();
        _pollingTimer = Timer(Duration(seconds: pollInterval), _fetchRadarData);
        _fetchRadarAlerts();
        _fetchRadarForecast();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _forecastTimer?.cancel();
    _alertsTimer?.cancel();
    _radarForecastTimer?.cancel();
    _notificationSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leadingWidth: 100,
        leading: const Padding(
            padding: EdgeInsets.only(left: 20.0),
            child: Center(
              child: FiggyLogo(
                size: 24,
                showText: false,
              ),
            ),
          ),
        title: Text(
          'Radar',
          style: AppTypography.h3.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20.0),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                color: Colors.black,
                size: 24,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: _isLoading
            ? const Padding(
                padding: EdgeInsets.all(40.0),
                child: Center(child: CircularProgressIndicator()),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: _buildTopTabs(),
                  ),
                  const SizedBox(height: 24),
                  if (_selectedTab == 1) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: _buildForecastSection(),
                    ),
                  ] else if (_selectedTab == 2) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: _buildAlertsSection(),
                    ),
                  ] else ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: _buildRiskBanner(),
                    ),
                    const SizedBox(height: 32),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Text(
                        'ZONE COMPASS',
                        style: AppTypography.small.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildZoneCompassChart(),
                    const SizedBox(height: 32),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Text(
                        'ZONES — TAP TO GO',
                        style: AppTypography.small.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: _buildZoneList(),
                    ),
                    const SizedBox(height: 32),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Text(
                        'YOUR EARNINGS TODAY',
                        style: AppTypography.small.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: _buildEarningsRow(),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: _buildClaimStatusBanner(),
                    ),
                  ],
                  const SizedBox(height: 100),
                ],
              ),
      ),
    );
  }

  Widget _buildTopTabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildTabItem(0, 'Right now'),
          const SizedBox(width: 4),
          _buildTabItem(1, 'Next 4 hrs'),
          const SizedBox(width: 4),
          _buildTabItem(2, 'All alerts'),
        ],
      ),
    );
  }

  Widget _buildTabItem(int index, String label) {
    bool isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(
              color: isSelected
                  ? AppColors.brandPrimary
                  : AppColors.textSecondary,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRiskBanner() {
    if (_radarData == null) return const SizedBox.shrink();
    final verdict = _radarData!['verdict'] as Map<String, dynamic>? ?? {};

    final stateStr = verdict['state'] as String? ?? 'good';
    Color bgColor = const Color(0xFFF0FDF4); // green
    Color borderColor = const Color(0xFFBBF7D0);
    Color textColor = const Color(0xFF166534);
    Color pillBg = const Color(0xFFDCFCE7);

    if (stateStr == 'moderate') {
      bgColor = const Color(0xFFFFF7ED); // orange
      borderColor = const Color(0xFFFED7AA);
      textColor = const Color(0xFF9A3412);
      pillBg = const Color(0xFFFFEDD5);
    } else if (stateStr == 'high_risk') {
      bgColor = const Color(0xFFFEF2F2); // red
      borderColor = const Color(0xFFFECACA);
      textColor = const Color(0xFF991B1B);
      pillBg = const Color(0xFFFEE2E2);
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                verdict['title'] ?? '',
                style: AppTypography.h3.copyWith(
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: pillBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  verdict['pill_label'] ?? '',
                  style: AppTypography.small.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            verdict['subtitle'] ?? '',
            style: AppTypography.bodyMedium.copyWith(
              color: textColor,
              height: 1.5,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildZoneCompassChart() {
    // Fixed chart diameter — keeps it compact regardless of screen width
    const double chartDiameter = 280.0;
    const double cx = chartDiameter / 2;
    const double cy = chartDiameter / 2;

    // Ring radii (proportional to fixed chart size)
    const rInner = chartDiameter * 0.10;
    const rSafe = chartDiameter * 0.22;
    const rCaution = chartDiameter * 0.38;
    const rAvoid = chartDiameter * 0.50;

    // Zone positions
    final dD = Offset(
      cx + math.cos(-math.pi * 0.5) * rCaution * 0.9,
      cy + math.sin(-math.pi * 0.5) * rCaution * 0.9,
    );
    final dB = Offset(
      cx + math.cos(math.pi * 0.9) * rCaution * 0.78,
      cy + math.sin(math.pi * 0.9) * rCaution * 0.78,
    );
    final dE = Offset(
      cx + math.cos(-math.pi * 0.08) * rCaution * 0.85,
      cy + math.sin(-math.pi * 0.08) * rCaution * 0.85,
    );
    final dA = Offset(
      cx + math.cos(math.pi * 0.65) * rSafe * 1.5,
      cy + math.sin(math.pi * 0.65) * rSafe * 1.5,
    );
    final dC = Offset(
      cx + math.cos(math.pi * 0.28) * rSafe * 1.5,
      cy + math.sin(math.pi * 0.28) * rSafe * 1.5,
    );

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F5F2),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Center(
        child: SizedBox(
          width: chartDiameter,
          height: chartDiameter,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // ── Rings painter ──────────────────────────────────────────────
              Positioned.fill(
                child: CustomPaint(
                  painter: _CompassPainter(
                    rInner: rInner,
                    rSafe: rSafe,
                    rCaution: rCaution,
                    rAvoid: rAvoid,
                    zoneCOffset: dC,
                    center: const Offset(cx, cy),
                  ),
                ),
              ),

              // ── Avoid label (top) ───────────────────────────────────────────
              const Positioned(
                top: 6,
                left: 0,
                right: 0,
                child: Center(
                  child: Text(
                    'Avoid',
                    style: TextStyle(
                      color: Color(0xFFEF4444),
                      fontWeight: FontWeight.w700,
                      fontSize: 10,
                    ),
                  ),
                ),
              ),
              // ── Safe label (left) ──────────────────────────────────────────
              Positioned(
                left: 6,
                top: cy - 8,
                child: const Text(
                  'Safe',
                  style: TextStyle(
                    color: Color(0xFF22C55E),
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                ),
              ),
              // ── Caution label (right) ──────────────────────────────────────
              Positioned(
                right: 6,
                top: cy - 8,
                child: const Text(
                  'Caution',
                  style: TextStyle(
                    color: Color(0xFFF59E0B),
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                ),
              ),
              // ── Safe label (bottom) ────────────────────────────────────────
              const Positioned(
                bottom: 6,
                left: 0,
                right: 0,
                child: Center(
                  child: Text(
                    'Safe',
                    style: TextStyle(
                      color: Color(0xFF22C55E),
                      fontWeight: FontWeight.w700,
                      fontSize: 10,
                    ),
                  ),
                ),
              ),

              // ── Zone D (top — red avoid) ───────────────────────────────────
              Positioned(
                left: dD.dx - 22,
                top: dD.dy - 26,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEF4444),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Zone D',
                      style: TextStyle(
                        color: Color(0xFF7F1D1D),
                        fontWeight: FontWeight.w700,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Zone B (left — orange) ─────────────────────────────────────
              Positioned(
                left: dB.dx - 22,
                top: dB.dy - 22,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 11,
                      height: 11,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF97316),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Zone B',
                      style: TextStyle(
                        color: Color(0xFF1C1917),
                        fontWeight: FontWeight.w700,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Zone E (right — orange) ────────────────────────────────────
              Positioned(
                left: dE.dx - 22,
                top: dE.dy - 22,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 11,
                      height: 11,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF97316),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Zone E',
                      style: TextStyle(
                        color: Color(0xFF1C1917),
                        fontWeight: FontWeight.w700,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Zone A (bottom-left — green + check) ──────────────────────
              Positioned(
                left: dA.dx - 26,
                top: dA.dy - 20,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: Color(0xFF22C55E),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(
                          Icons.check_circle_rounded,
                          color: Color(0xFF22C55E),
                          size: 12,
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Zone A',
                      style: TextStyle(
                        color: Color(0xFF1C1917),
                        fontWeight: FontWeight.w700,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Zone C (bottom-right — badge) ──────────────────────────────
              Positioned(
                left: dC.dx - 30,
                top: dC.dy - 20,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF97316),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Color(0xFFFBD38D),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(color: Colors.black12, blurRadius: 4),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Zone C',
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.w900,
                              fontSize: 10,
                              height: 1.2,
                            ),
                          ),
                          Text(
                            'Best now',
                            style: TextStyle(
                              color: Color(0xFF9A3412),
                              fontWeight: FontWeight.w600,
                              fontSize: 8,
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ── Center — You / T Nagar ─────────────────────────────────────
              Positioned(
                left: cx - 28,
                top: cy - 28,
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEA7B4B).withOpacity(0.9),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFEA7B4B).withOpacity(0.3),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Text(
                        'You',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        'T Nagar',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 8,
                          height: 1.1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildForecastSection() {
    if (_isRadarForecastLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40.0),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_radarForecastData == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40.0),
        child: Center(child: Text('Unable to load forecast.')),
      );
    }

    final verdict =
        _radarForecastData!['verdict'] as Map<String, dynamic>? ?? {};
    final blocks = _radarForecastData!['blocks'] as List<dynamic>? ?? [];
    final bestWindowLabel =
        _radarForecastData!['best_window_label'] as String? ?? '';
    final bestWindowInr =
        _radarForecastData!['best_window_est_inr'] as int? ?? 0;
    final bestWindowPct =
        _radarForecastData!['best_window_pct_above_avg'] as int? ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Verdict banner
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFECFDF5),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFBBF7D0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                verdict['title'] ?? 'Weather forecast',
                style: AppTypography.h3.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF166534),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                verdict['subtitle'] ?? '',
                style: AppTypography.bodyMedium.copyWith(
                  color: const Color(0xFF166534),
                  height: 1.5,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),

        // Time blocks
        ...blocks.map((blockRaw) {
          final block = blockRaw as Map<String, dynamic>;
          final status = block['status'] as String? ?? 'active';
          final severity = block['severity'] as String? ?? 'high';
          final fillPct = block['fill_pct'] as int? ?? 0;

          Color bgColor;
          Color borderColor;
          Color textColor;

          if (fillPct >= 60) {
            bgColor = const Color(0xFFFEF2F2);
            borderColor = const Color(0xFFFECACA);
            textColor = const Color(0xFF991B1B);
          } else if (fillPct >= 30) {
            bgColor = const Color(0xFFFFF7ED);
            borderColor = const Color(0xFFFED7AA);
            textColor = const Color(0xFF9A3412);
          } else {
            bgColor = const Color(0xFFECFDF5);
            borderColor = const Color(0xFFBBF7D0);
            textColor = const Color(0xFF166534);
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        block['label'] ?? '',
                        style: AppTypography.h3.copyWith(
                          fontWeight: FontWeight.w800,
                          color: textColor,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: borderColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          block['badge'] ?? '',
                          style: AppTypography.small.copyWith(
                            color: textColor,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Fill bar
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: fillPct / 100.0,
                      child: Container(
                        decoration: BoxDecoration(
                          color: borderColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    block['subtitle'] ?? '',
                    style: AppTypography.bodyMedium.copyWith(
                      color: textColor,
                      height: 1.5,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),

        const SizedBox(height: 24),

        // Best window summary
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFBBF7D0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Best window: $bestWindowLabel',
                style: AppTypography.h3.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF166534),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '₹$bestWindowInr expected · +$bestWindowPct% above average',
                style: AppTypography.bodyMedium.copyWith(
                  color: const Color(0xFF166534),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAlertsSection() {
    if (_isAlertsLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40.0),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_alertData == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40.0),
        child: Center(child: Text('Unable to load alerts.')),
      );
    }

    final alerts = _alertData!['alerts'] as List<dynamic>? ?? [];
    final allClear = _alertData!['all_clear'] as bool? ?? false;

    if (allClear) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFECFDF5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFBBF7D0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'All clear in your area',
              style: TextStyle(
                color: Color(0xFF166534),
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Good conditions for riding · keep the route safe and steady.',
              style: TextStyle(
                color: Color(0xFF166534),
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ],
        ),
      );
    }

    if (alerts.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40.0),
        child: Center(child: Text('No alerts for your zone at the moment.')),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: alerts.map((rawAlert) {
        final alert = rawAlert as Map<String, dynamic>;
        final severity = alert['severity'] as String? ?? 'watch';
        final Color leftColor;
        switch (severity) {
          case 'high':
            leftColor = const Color(0xFFE24B4A);
            break;
          case 'medium':
            leftColor = const Color(0xFFEF9F27);
            break;
          case 'watch':
            leftColor = const Color(0xFF378ADD);
            break;
          default:
            leftColor = const Color(0xFF378ADD);
        }

        return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
              boxShadow: severity == 'high'
                  ? [
                      BoxShadow(
                        color: leftColor.withAlpha((0.15 * 255).round()),
                        blurRadius: 14,
                        spreadRadius: 0,
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: [
                Container(
                  width: 6,
                  height: 100,
                  decoration: BoxDecoration(
                    color: leftColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      bottomLeft: Radius.circular(16),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          alert['title'] ?? '',
                          style: AppTypography.h3.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          alert['subtitle'] ?? '',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: leftColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                severity.toUpperCase(),
                                style: AppTypography.small.copyWith(
                                  color: leftColor,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              alert['type'] ?? '',
                              style: AppTypography.small.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildZoneList() {
    if (_radarData == null) return const SizedBox.shrink();
    final zonesRaw = _radarData!['zones'] as List<dynamic>? ?? [];

    return Column(
      children: zonesRaw.map((z) {
        final zoneObj = z as Map<String, dynamic>;
        Color statusColor = Colors.grey;
        String statusLabel = 'Safe';
        switch (zoneObj['status']) {
          case 'best':
            statusColor = AppColors.brandPrimary;
            statusLabel = 'Best now';
            break;
          case 'safe':
            statusColor = Colors.green;
            statusLabel = 'Safe';
            break;
          case 'caution':
            statusColor = Colors.orange;
            statusLabel = 'Caution';
            break;
          case 'avoid':
            statusColor = Colors.red;
            statusLabel = 'Avoid';
            break;
        }

        // Add dynamic earnings tag if present
        final badges = <String>[];
        if (zoneObj['earnings_boost_inr'] != null) {
          badges.add('+₹${zoneObj['earnings_boost_inr']} boost');
        }
        badges.addAll(
          (zoneObj['tags'] as List<dynamic>? ?? []).map((e) => e.toString()),
        );

        return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: _buildZoneCard(
            zone: zoneObj['name'] ?? '',
            zoneKey: zoneObj['id'] ?? '',
            distance: '${zoneObj['distance_km']} km',
            time: '${zoneObj['eta_min']} min away',
            status: statusLabel,
            statusColor: statusColor,
            badges: badges,
            isRecommended: zoneObj['recommended'] == true,
            isAlternative:
                zoneObj['status'] == 'safe' && zoneObj['recommended'] != true,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildZoneCard({
    required String zone,
    required String zoneKey,
    required String distance,
    required String time,
    required String status,
    required Color statusColor,
    required List<String> badges,
    bool isRecommended = false,
    bool isAlternative = false,
    Widget? child,
  }) {
    return _PressableZoneCard(
      isRecommended: isRecommended,
      onTap: () {
        // Mock deep link or navigation
        debugPrint('Tapped zone $zone');
      },
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      zoneKey,
                      style: AppTypography.h3.copyWith(color: statusColor),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        zone,
                        style: AppTypography.bodyLarge.copyWith(
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        '$distance • $time',
                        style: AppTypography.bodySmall,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    status,
                    style: AppTypography.small.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: badges.map((b) => _buildBadge(b)).toList(),
            ),
            if (child != null) ...[
              const SizedBox(height: 16),
              const Divider(height: 1, color: Color(0xFFF3F4F6)),
              const SizedBox(height: 16),
              child,
            ] else if (isRecommended) ...[
              const SizedBox(height: 16),
              const Divider(height: 1, color: Color(0xFFF3F4F6)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Recommended for you', style: AppTypography.small),
                  _buildActionChip('Head here →'),
                ],
              ),
            ] else if (isAlternative) ...[
              const SizedBox(height: 16),
              const Divider(height: 1, color: Color(0xFFF3F4F6)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Good alternative', style: AppTypography.small),
                  _buildActionChip('Go here'),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String label) {
    bool isBoost = label.contains('₹');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isBoost ? const Color(0xFFECFDF5) : const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isBoost
              ? const Color(0xFF10B981).withOpacity(0.5)
              : Colors.transparent,
        ),
      ),
      child: Text(
        label,
        style: AppTypography.small.copyWith(
          color: isBoost ? const Color(0xFF059669) : AppColors.textSecondary,
          fontWeight: FontWeight.w600,
          fontSize: 11,
        ),
      ),
    );
  }

  Widget _buildActionChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        label,
        style: AppTypography.bodySmall.copyWith(
          color: Colors.black,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildZoneActionRow(String label, String action) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.small),
        _buildActionChip(action),
      ],
    );
  }

  Widget _buildEarningsRow() {
    if (_isForecastLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_forecastData == null) {
      return Text('Failed to load earnings', style: AppTypography.small);
    }

    final data = _forecastData!;
    final rides = data['rides_completed'] ?? 0;
    final activeClaim = data['active_claim_payout_inr'];
    final expected = data['expected_no_disruption_inr'] ?? 0;
    final netWithProtection = data['net_with_protection_inr'] ?? 0;

    String rightCardLabel;
    String rightCardSub;
    bool rightCardHighlight;
    int rightCardEffectiveValue;

    if (activeClaim != null) {
      rightCardLabel = 'With protection';
      rightCardEffectiveValue = netWithProtection;
      rightCardSub = '+₹$activeClaim claim';
      rightCardHighlight = true;
    } else {
      rightCardLabel = 'Expected today';
      rightCardEffectiveValue = expected;
      rightCardSub = '';
      rightCardHighlight = false;
    }

    return Row(
      children: [
        Expanded(
          child: _AnimatedEarningsCard(
            label: 'Earned so far',
            previousValue: _previousEarned,
            currentValue: _currentEarned,
            sub: '$rides rides done',
            isHighlight: false,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _AnimatedEarningsCard(
            label: rightCardLabel,
            previousValue: null,
            currentValue: rightCardEffectiveValue,
            sub: rightCardSub,
            isHighlight: rightCardHighlight,
          ),
        ),
      ],
    );
  }

  Widget _buildEarningCard(
    String label,
    String value,
    String sub, {
    bool isHighlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.small),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTypography.h1.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            sub,
            style: AppTypography.small.copyWith(
              color: isHighlight
                  ? AppColors.brandPrimary
                  : AppColors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClaimStatusBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFED7AA).withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFED7AA)),
            ),
            child: const Icon(
              Icons.verified_user_outlined,
              color: Colors.orange,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Smart Plan · claim processing',
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                  ),
                ),
                Text(
                  '₹198 coming for rain disruption · tap to track',
                  style: AppTypography.bodySmall.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedEarningsCard extends StatefulWidget {
  final String label;
  final int? previousValue;
  final int currentValue;
  final String sub;
  final bool isHighlight;

  const _AnimatedEarningsCard({
    required this.label,
    this.previousValue,
    required this.currentValue,
    required this.sub,
    this.isHighlight = false,
  });

  @override
  State<_AnimatedEarningsCard> createState() => _AnimatedEarningsCardState();
}

class _AnimatedEarningsCardState extends State<_AnimatedEarningsCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  bool _counterFinished = false;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );

    if (widget.previousValue == null ||
        (widget.previousValue == widget.currentValue &&
            widget.currentValue != 0)) {
      _counterFinished = true;
      _fadeController.value = 1.0;
    } else {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) {
          setState(() {
            _counterFinished = true;
          });
          _fadeController.forward();
        }
      });
    }
  }

  @override
  void didUpdateWidget(_AnimatedEarningsCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentValue != widget.currentValue) {
      if (widget.previousValue != null &&
          widget.previousValue != widget.currentValue) {
        _counterFinished = false;
        _fadeController.reset();
        Future.delayed(const Duration(milliseconds: 600), () {
          if (mounted) {
            setState(() {
              _counterFinished = true;
            });
            _fadeController.forward();
          }
        });
      } else {
        _counterFinished = true;
        _fadeController.value = 1.0;
      }
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.label, style: AppTypography.small),
          const SizedBox(height: 4),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(
              begin: (widget.previousValue ?? widget.currentValue).toDouble(),
              end: widget.currentValue.toDouble(),
            ),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOut,
            builder: (context, value, child) {
              return Text(
                '₹${value.toInt()}',
                style: AppTypography.h1.copyWith(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              );
            },
          ),
          if (widget.sub.isNotEmpty)
            Opacity(
              opacity: _counterFinished ? 1.0 : 0.0,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Text(
                  widget.sub,
                  style: AppTypography.small.copyWith(
                    color: widget.isHighlight
                        ? const Color(0xFF059669)
                        : AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            )
          else
            const SizedBox(height: 14),
        ],
      ),
    );
  }
}

class _CompassPainter extends CustomPainter {
  final double rInner;
  final double rSafe;
  final double rCaution;
  final double rAvoid;
  final Offset zoneCOffset;
  final Offset center;

  const _CompassPainter({
    required this.rInner,
    required this.rSafe,
    required this.rCaution,
    required this.rAvoid,
    required this.zoneCOffset,
    required this.center,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // ── Filled zones (outermost to innermost) ─────────────────────────────
    // Avoid zone — light red
    canvas.drawCircle(
      center,
      rAvoid,
      Paint()
        ..color = const Color(0xFFFEE2E2)
        ..style = PaintingStyle.fill,
    );

    // Ring outline for avoid
    canvas.drawCircle(
      center,
      rAvoid,
      Paint()
        ..color = const Color(0xFFFCA5A5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // Caution zone — light amber
    canvas.drawCircle(
      center,
      rCaution,
      Paint()
        ..color = const Color(0xFFFEF3C7)
        ..style = PaintingStyle.fill,
    );

    canvas.drawCircle(
      center,
      rCaution,
      Paint()
        ..color = const Color(0xFFFCD34D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // Safe zone — light green
    canvas.drawCircle(
      center,
      rSafe,
      Paint()
        ..color = const Color(0xFFDCFCE7)
        ..style = PaintingStyle.fill,
    );

    canvas.drawCircle(
      center,
      rSafe,
      Paint()
        ..color = const Color(0xFF86EFAC)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // Inner (You) zone — salmon/coral
    canvas.drawCircle(
      center,
      rInner + 4,
      Paint()
        ..color = const Color(0xFFEA7B4B).withOpacity(0.15)
        ..style = PaintingStyle.fill,
    );

    // ── Dashed line from center to Zone C ────────────────────────────────
    final dashPaint = Paint()
      ..color = const Color(0xFFF97316).withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    final dx = zoneCOffset.dx - center.dx;
    final dy = zoneCOffset.dy - center.dy;
    final len = math.sqrt(dx * dx + dy * dy);
    const dashLen = 5.0;
    const gapLen = 4.0;
    double drawn = rInner + 6;
    while (drawn < len - 10) {
      final t0 = drawn / len;
      final t1 = math.min((drawn + dashLen) / len, 1.0);
      canvas.drawLine(
        Offset(center.dx + dx * t0, center.dy + dy * t0),
        Offset(center.dx + dx * t1, center.dy + dy * t1),
        dashPaint,
      );
      drawn += dashLen + gapLen;
    }
  }

  @override
  bool shouldRepaint(covariant _CompassPainter old) =>
      old.rInner != rInner || old.rCaution != rCaution;
}

class _PressableZoneCard extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final bool isRecommended;

  const _PressableZoneCard({
    required this.child,
    required this.onTap,
    required this.isRecommended,
  });

  @override
  State<_PressableZoneCard> createState() => _PressableZoneCardState();
}

class _PressableZoneCardState extends State<_PressableZoneCard> {
  bool _isPressed = false;
  bool _isFlashing = false;

  void _handleTap() {
    setState(() {
      _isFlashing = true;
    });
    // Flash duration 100ms
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        setState(() {
          _isFlashing = false;
        });
      }
    });
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: _handleTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 80),
        curve: Curves.easeIn,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _isFlashing
                  ? const Color(0xFFFF6B00)
                  : (widget.isRecommended
                      ? AppColors.brandPrimary
                      : AppColors.border),
              width: (widget.isRecommended || _isFlashing) ? 1.5 : 1,
            ),
            boxShadow: _isPressed
                ? []
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          clipBehavior: Clip.antiAlias,
          child: widget.child,
        ),
      ),
    );
  }
}
