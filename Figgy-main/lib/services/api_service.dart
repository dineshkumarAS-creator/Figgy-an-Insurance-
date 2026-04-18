/// api_service.dart
/// -----------------
/// Central HTTP client for the Figgy Flutter app.
<<<<<<< HEAD
=======
/// All communication with the Flask backend goes through this class.
///
/// Base URL: http://10.0.2.2:5000 (Android emulator → localhost)
///           http://localhost:5000  (web / desktop)
///
/// Sections:
///   - Worker
///   - Payment (Razorpay order creation)
///   - Claims  ← added in this session
library;
>>>>>>> d61184ab2b7c6787afa4d2a22a3af451dc3e6b7d

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:figgy_app/config/api_base_url.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  const ApiException(this.message, {this.statusCode});
  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiService {
  static final String _baseUrl = figgyApiBaseUrl;
  static const Map<String, String> _jsonHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  static const Duration _timeout = Duration(seconds: 25);

  // ─────────────────────────────────────────────────────────────────────────
  // WORKER
  // ─────────────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> fetchWorker(String workerId) async {
    final uri = Uri.parse('$_baseUrl/api/worker/$workerId');
    try {
<<<<<<< HEAD
      final response = await http.get(uri, headers: _jsonHeaders).timeout(_timeout);
=======
      final response = await http
          .get(uri, headers: _jsonHeaders)
          .timeout(_timeout);
>>>>>>> d61184ab2b7c6787afa4d2a22a3af451dc3e6b7d
      final body = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200) return body;
      throw ApiException(body['message'] ?? 'Failed to fetch worker', statusCode: response.statusCode);
    } catch (e) {
      debugPrint('[ApiService.fetchWorker] Error: $e');
      rethrow;
    }
  }

<<<<<<< HEAD
  Future<Map<String, dynamic>> updateWorkerProfile(String workerId, Map<String, dynamic> data) async {
    final uri = Uri.parse('$_baseUrl/api/worker/update_profile');
    try {
      final response = await http.post(uri, headers: _jsonHeaders,
        body: json.encode({'worker_id': workerId, ...data}),
      ).timeout(_timeout);
=======
  /// GET /api/worker/earnings_forecast?worker_id=<id>&date=today
  Future<Map<String, dynamic>> getEarningsForecast(String workerId) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final uri = Uri.parse(
      '$_baseUrl/api/worker/earnings_forecast?worker_id=$workerId&date=today&_t=$timestamp',
    );
    try {
      final response = await http
          .get(uri, headers: _jsonHeaders)
          .timeout(_timeout);
      final body = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200) return body;
      throw ApiException(body['error'] ?? 'Failed to fetch earnings forecast');
    } catch (e) {
      debugPrint('[ApiService.getEarningsForecast] Error: $e');
      rethrow;
    }
  }
  // ─────────────────────────────────────────────────────────────────────────
  // PAYMENT
  // ─────────────────────────────────────────────────────────────────────────

  /// Create a Razorpay order for GigShield activation.
  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> payload) async {
    final uri = Uri.parse('$_baseUrl/api/payment/create_order');
    try {
      final response = await http
          .post(uri, headers: _jsonHeaders, body: json.encode(payload))
          .timeout(_timeout);
      final body = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200 || response.statusCode == 201) return body;
      throw ApiException(
        body['message'] ?? 'Failed to create order',
        statusCode: response.statusCode,
      );
    } catch (e) {
      debugPrint('[ApiService.createOrder] Error: $e');
      rethrow;
    }
  }

  /// POST /api/worker/update_profile
  /// Updates UPI ID or other worker metadata.
  Future<Map<String, dynamic>> updateWorkerProfile(
    String workerId,
    Map<String, dynamic> data,
  ) async {
    final uri = Uri.parse('$_baseUrl/api/worker/update_profile');
    try {
      final response = await http
          .post(
            uri,
            headers: _jsonHeaders,
            body: json.encode({'worker_id': workerId, ...data}),
          )
          .timeout(_timeout);
>>>>>>> d61184ab2b7c6787afa4d2a22a3af451dc3e6b7d
      final body = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200) return body;
      throw ApiException(
        body['message'] ?? 'Profile update failed',
        statusCode: response.statusCode,
      );
    } catch (e) {
      debugPrint('[ApiService.updateWorkerProfile] Error: $e');
      rethrow;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // PROFILE
  // ─────────────────────────────────────────────────────────────────────────

  /// GET /profile/<worker_id>
  /// Returns: { name, location, incomeType, stats, wallet, activePlan }
  Future<Map<String, dynamic>> getProfile(String workerId) async {
    final uri = Uri.parse('$_baseUrl/profile/$workerId');
    try {
      final response = await http.get(uri, headers: _jsonHeaders).timeout(_timeout);
      final body = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200) return body;
      throw ApiException(body['error'] ?? 'Failed to fetch profile', statusCode: response.statusCode);
    } catch (e) {
      debugPrint('[ApiService.getProfile] Error: $e');
      rethrow;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // WALLET
  // ─────────────────────────────────────────────────────────────────────────

  /// GET /wallet/<worker_id>?type=payout|premium|pending
  /// Returns: { balance, upi, transactions: [...] }
  Future<Map<String, dynamic>> getWallet(String workerId, {String type = 'all'}) async {
    final uri = Uri.parse('$_baseUrl/wallet/$workerId?type=$type');
    try {
      final response = await http.get(uri, headers: _jsonHeaders).timeout(_timeout);
      final body = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200) return body;
      throw ApiException(body['error'] ?? 'Failed to fetch wallet', statusCode: response.statusCode);
    } catch (e) {
      debugPrint('[ApiService.getWallet] Error: $e');
      rethrow;
    }
  }

  /// POST /wallet/withdraw
  /// Body: { amount }
  /// Returns: { message, balance }
  Future<Map<String, dynamic>> withdrawWallet(double amount) async {
    final uri = Uri.parse('$_baseUrl/wallet/withdraw');
    try {
      final response = await http.post(uri, headers: _jsonHeaders,
        body: json.encode({'amount': amount}),
      ).timeout(_timeout);
      final body = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200) return body;
      throw ApiException(body['error'] ?? 'Withdrawal failed', statusCode: response.statusCode);
    } catch (e) {
      debugPrint('[ApiService.withdrawWallet] Error: $e');
      rethrow;
    }
  }

  /// POST /wallet/update-upi
  /// Body: { upi }
  Future<Map<String, dynamic>> updateUpi(String upi) async {
    final uri = Uri.parse('$_baseUrl/wallet/update-upi');
    try {
      final response = await http.post(uri, headers: _jsonHeaders,
        body: json.encode({'upi': upi}),
      ).timeout(_timeout);
      final body = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200) return body;
      throw ApiException(body['error'] ?? 'UPI update failed', statusCode: response.statusCode);
    } catch (e) {
      debugPrint('[ApiService.updateUpi] Error: $e');
      rethrow;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // POLICIES
  // ─────────────────────────────────────────────────────────────────────────

  /// GET /policies/<worker_id>
  /// Returns: { active: {...}, past: [...] }
  Future<Map<String, dynamic>> getPolicies(String workerId) async {
    final uri = Uri.parse('$_baseUrl/policies/$workerId');
    try {
      final response = await http.get(uri, headers: _jsonHeaders).timeout(_timeout);
      final body = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200) return body;
      throw ApiException(body['error'] ?? 'Failed to fetch policies', statusCode: response.statusCode);
    } catch (e) {
      debugPrint('[ApiService.getPolicies] Error: $e');
      rethrow;
    }
  }

  /// POST /policies/cancel
  /// Body: { reason }
  /// Returns: { message, reason }
  Future<Map<String, dynamic>> cancelPolicy(String reason) async {
    final uri = Uri.parse('$_baseUrl/policies/cancel');
    try {
      final response = await http.post(uri, headers: _jsonHeaders,
        body: json.encode({'reason': reason}),
      ).timeout(_timeout);
      final body = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200) return body;
      throw ApiException(body['error'] ?? 'Cancellation failed', statusCode: response.statusCode);
    } catch (e) {
      debugPrint('[ApiService.cancelPolicy] Error: $e');
      rethrow;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // PAYMENT
  // ─────────────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> payload) async {
    final uri = Uri.parse('$_baseUrl/api/payment/create_order');
    try {
      final response = await http.post(uri, headers: _jsonHeaders,
        body: json.encode(payload),
      ).timeout(_timeout);
      final body = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200 || response.statusCode == 201) return body;
      throw ApiException(body['message'] ?? 'Failed to create order', statusCode: response.statusCode);
    } catch (e) {
      debugPrint('[ApiService.createOrder] Error: $e');
      rethrow;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // CLAIMS
  // ─────────────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> submitManualClaim(Map<String, dynamic> claimData) async {
    final uri = Uri.parse('$_baseUrl/api/claim/manual');
    try {
<<<<<<< HEAD
      final response = await http.post(uri, headers: _jsonHeaders,
        body: json.encode(claimData),
      ).timeout(_timeout);
=======
      final response = await http
          .post(uri, headers: _jsonHeaders, body: json.encode(claimData))
          .timeout(_timeout);

>>>>>>> d61184ab2b7c6787afa4d2a22a3af451dc3e6b7d
      final body = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 201) return body;
      throw ApiException(body['message'] ?? 'Failed to submit claim', statusCode: response.statusCode);
    } catch (e) {
<<<<<<< HEAD
=======
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Connection refused')) {
        throw const ApiException('Backend server offline. Is Flask running?');
      }
>>>>>>> d61184ab2b7c6787afa4d2a22a3af451dc3e6b7d
      debugPrint('[ApiService.submitManualClaim] Error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> pollClaimStatus(String claimId) async {
    final uri = Uri.parse('$_baseUrl/api/claim/status/$claimId');
    try {
<<<<<<< HEAD
      final response = await http.get(uri, headers: _jsonHeaders).timeout(_timeout);
=======
      final response = await http
          .get(uri, headers: _jsonHeaders)
          .timeout(_timeout);

>>>>>>> d61184ab2b7c6787afa4d2a22a3af451dc3e6b7d
      final body = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200) return body;
      if (response.statusCode == 404) throw const ApiException('Claim not found', statusCode: 404);
      throw ApiException(body['message'] ?? 'Failed to fetch claim status', statusCode: response.statusCode);
    } catch (e) {
      debugPrint('[ApiService.pollClaimStatus] $claimId — Error: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getClaimList(String workerId) async {
    final uri = Uri.parse('$_baseUrl/api/claim/list/$workerId');
    try {
<<<<<<< HEAD
      final response = await http.get(uri, headers: _jsonHeaders).timeout(_timeout);
=======
      final response = await http
          .get(uri, headers: _jsonHeaders)
          .timeout(_timeout);

>>>>>>> d61184ab2b7c6787afa4d2a22a3af451dc3e6b7d
      final body = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200) {
        final rawList = body['claims'] as List<dynamic>? ?? [];
        return rawList.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
      throw ApiException(body['message'] ?? 'Failed to fetch claim list', statusCode: response.statusCode);
    } catch (e) {
      debugPrint('[ApiService.getClaimList] $workerId — Error: $e');
      rethrow;
    }
  }

  /// POST /api/claims/auto-trigger
  /// Body: { worker_id, zone }
  /// Returns: { claim_id, status, triggered_by, worker_id, zone, created_at }
  Future<Map<String, dynamic>> triggerAutoClaim(String workerId, String zone) async {
    final uri = Uri.parse('$_baseUrl/api/claims/auto-trigger');
    try {
      final response = await http.post(uri, headers: _jsonHeaders,
        body: json.encode({'worker_id': workerId, 'zone': zone}),
      ).timeout(_timeout);
      final body = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 201) return body;
      throw ApiException(body['error'] ?? 'Auto trigger failed', statusCode: response.statusCode);
    } catch (e) {
      debugPrint('[ApiService.triggerAutoClaim] Error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> submitAutoClaim({
    String zone = 'North', double rainMmHr = 52.0,
    double tempC = 36.0, int aqi = 350,
  }) async {
    final uri = Uri.parse('$_baseUrl/api/claim/auto_trigger');
    final payload = {
<<<<<<< HEAD
      'zone': zone, 'rain_mm_hr': rainMmHr,
      'temp_c': tempC, 'aqi': aqi,
=======
      'zone': zone,
      'rain_mm_hr': rainMmHr,
      'temp_c': tempC,
      'aqi': aqi,
>>>>>>> d61184ab2b7c6787afa4d2a22a3af451dc3e6b7d
      'timestamp': DateTime.now().toUtc().toIso8601String(),
    };
    try {
<<<<<<< HEAD
      final response = await http.post(uri, headers: _jsonHeaders,
        body: json.encode(payload),
      ).timeout(_timeout);
=======
      final response = await http
          .post(uri, headers: _jsonHeaders, body: json.encode(payload))
          .timeout(_timeout);

>>>>>>> d61184ab2b7c6787afa4d2a22a3af451dc3e6b7d
      final body = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200) return body;
      throw ApiException(body['message'] ?? 'Auto trigger failed', statusCode: response.statusCode);
    } catch (e) {
      debugPrint('[ApiService.submitAutoClaim] zone=$zone — Error: $e');
      rethrow;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // WEATHER
  // ─────────────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getZoneDemand(String zone) async {
    final uri = Uri.parse('$_baseUrl/api/demand/zone/$zone');
    try {
      final response = await http
          .get(uri, headers: _jsonHeaders)
          .timeout(_timeout);
      final body = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200) return body;
      throw ApiException(body['message'] ?? 'Failed to fetch zone demand', statusCode: response.statusCode);
    } catch (e) {
      debugPrint('[ApiService.getZoneDemand] $zone — Error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getZoneWeather(String zoneName) async {
    final uri = Uri.parse('$_baseUrl/api/weather/zone/$zoneName');
    try {
<<<<<<< HEAD
      final response = await http.get(uri, headers: _jsonHeaders).timeout(_timeout);
=======
      final response = await http
          .get(uri, headers: _jsonHeaders)
          .timeout(_timeout);

>>>>>>> d61184ab2b7c6787afa4d2a22a3af451dc3e6b7d
      final body = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200) return body;
      throw ApiException(body['error'] ?? 'Failed to fetch weather data', statusCode: response.statusCode);
    } catch (e) {
      debugPrint('[ApiService.getZoneWeather] $zoneName — Error: $e');
      rethrow;
    }
  }

  /// GET /api/radar/zones?worker_id=<id>&lat=<lat>&lng=<lng>
  ///
  /// Returns the zone radar list, compass geometries, and verdict.
  Future<Map<String, dynamic>> getRadarZones({
    required String workerId,
    required double lat,
    required double lng,
  }) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final uri = Uri.parse(
      '$_baseUrl/api/radar/zones?worker_id=$workerId&lat=$lat&lng=$lng&_t=$timestamp',
    );
    try {
      final response = await http
          .get(
            uri,
            headers: {
              ..._jsonHeaders,
              // Mock authorization for backend (if token required)
              'Authorization': 'Bearer placeholder_token',
            },
          )
          .timeout(_timeout);

      final body = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200) return body;

      throw ApiException(
        body['error'] ?? 'Failed to fetch radar zones',
        statusCode: response.statusCode,
      );
    } catch (e) {
      debugPrint('[ApiService.getRadarZones] Error: $e');
      rethrow;
    }
  }

  /// GET /api/radar/alerts?worker_zone=<zone>&worker_id=<id>
  ///
  /// Returns a list of radar alerts for the worker's current zone.
  Future<Map<String, dynamic>> getRadarAlerts({
    required String workerId,
    required String workerZone,
  }) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final encodedZone = Uri.encodeQueryComponent(workerZone);
    final uri = Uri.parse(
      '$_baseUrl/api/radar/alerts?worker_id=$workerId&worker_zone=$encodedZone&_t=$timestamp',
    );

    try {
      final response = await http
          .get(
            uri,
            headers: {
              ..._jsonHeaders,
              'Authorization': 'Bearer placeholder_token',
            },
          )
          .timeout(_timeout);

      final body = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200) return body;

      throw ApiException(
        body['error'] ?? 'Failed to fetch radar alerts',
        statusCode: response.statusCode,
      );
    } catch (e) {
      debugPrint('[ApiService.getRadarAlerts] Error: $e');
      rethrow;
    }
  }

  /// GET /api/radar/forecast?worker_id=<id>&hours=4&worker_zone=<zone>
  ///
  /// Returns a 4-hour weather forecast with time blocks and best window.
  Future<Map<String, dynamic>> getRadarForecast({
    required String workerId,
    required String workerZone,
    int hours = 4,
  }) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final encodedZone = Uri.encodeQueryComponent(workerZone);
    final uri = Uri.parse(
      '$_baseUrl/api/radar/forecast?worker_id=$workerId&worker_zone=$encodedZone&hours=$hours&_t=$timestamp',
    );

    try {
      final response = await http
          .get(
            uri,
            headers: {
              ..._jsonHeaders,
              'Authorization': 'Bearer placeholder_token',
            },
          )
          .timeout(_timeout);

      final body = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200) return body;

      throw ApiException(
        body['error'] ?? 'Failed to fetch radar forecast',
        statusCode: response.statusCode,
      );
    } catch (e) {
      debugPrint('[ApiService.getRadarForecast] Error: $e');
      rethrow;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // DEMO
  // ─────────────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> triggerDemoRain(String zoneName) async {
    final uri = Uri.parse('$_baseUrl/api/demo/trigger_rain');
    try {
      final prefs = await SharedPreferences.getInstance();
      final workerId = prefs.getString('worker_id');
<<<<<<< HEAD
      final payload = <String, dynamic>{'zone': zoneName, 'rain_mm_hr': 55.0};
      if (workerId != null) payload['worker_id'] = workerId;
      final response = await http.post(uri, headers: _jsonHeaders,
        body: json.encode(payload),
      ).timeout(_timeout);
=======

      final payload = {'zone': zoneName, 'rain_mm_hr': 55.0};
      if (workerId != null) {
        payload['worker_id'] = workerId;
      }

      final response = await http
          .post(uri, headers: _jsonHeaders, body: json.encode(payload))
          .timeout(_timeout);

>>>>>>> d61184ab2b7c6787afa4d2a22a3af451dc3e6b7d
      final body = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200) return body;
      throw ApiException(body['message'] ?? 'Failed to trigger demo rain', statusCode: response.statusCode);
    } catch (e) {
      debugPrint('[ApiService.triggerDemoRain] $zoneName — Error: $e');
      rethrow;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // NOTIFICATIONS
  // ─────────────────────────────────────────────────────────────────────────

  Future<void> updateFcmToken(String token) async {
    final uri = Uri.parse('$_baseUrl/api/worker/update_fcm_token');
    try {
      final prefs = await SharedPreferences.getInstance();
      final workerId = prefs.getString('worker_id');
      if (workerId == null) return;
<<<<<<< HEAD
      await http.post(uri, headers: _jsonHeaders,
        body: json.encode({'worker_id': workerId, 'fcm_token': token}),
      ).timeout(_timeout);
=======

      await http
          .post(
            uri,
            headers: _jsonHeaders,
            body: json.encode({'worker_id': workerId, 'fcm_token': token}),
          )
          .timeout(_timeout);
>>>>>>> d61184ab2b7c6787afa4d2a22a3af451dc3e6b7d
    } catch (e) {
      debugPrint('[ApiService.updateFcmToken] Error: $e');
    }
  }

<<<<<<< HEAD
=======
  /// POST /api/claim/retry_payment/:claimId
  ///
  /// Re-triggers a failed payout after the worker fixes their UPI ID.
>>>>>>> d61184ab2b7c6787afa4d2a22a3af451dc3e6b7d
  Future<Map<String, dynamic>> retryPayment(String claimId) async {
    final uri = Uri.parse('$_baseUrl/api/claim/retry_payment/$claimId');
    try {
      final response = await http
          .post(uri, headers: _jsonHeaders)
          .timeout(_timeout);
      final body = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200) return body;
      throw ApiException(body['message'] ?? 'Failed to retry payment');
    } catch (e) {
      debugPrint('[ApiService.retryPayment] $claimId — Error: $e');
      rethrow;
    }
  }

<<<<<<< HEAD
  Future<Map<String, dynamic>> appealClaim(String claimId, {required String statement}) async {
=======
  /// POST /api/claim/appeal/:claimId
  ///
  /// Disputes a rejected claim by providing a worker statement.
  Future<Map<String, dynamic>> appealClaim(
    String claimId, {
    required String statement,
  }) async {
>>>>>>> d61184ab2b7c6787afa4d2a22a3af451dc3e6b7d
    final uri = Uri.parse('$_baseUrl/api/claim/appeal/$claimId');
    try {
<<<<<<< HEAD
      final response = await http.post(uri, headers: _jsonHeaders,
        body: json.encode({'worker_statement': statement}),
      ).timeout(_timeout);
=======
      final response = await http
          .post(uri, headers: _jsonHeaders, body: bodyData)
          .timeout(_timeout);
>>>>>>> d61184ab2b7c6787afa4d2a22a3af451dc3e6b7d
      final body = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 201) return body;
      throw ApiException(body['message'] ?? 'Failed to file appeal');
    } catch (e) {
      debugPrint('[ApiService.appealClaim] $claimId — Error: $e');
      rethrow;
    }
  }
}