// services/paypack_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class PayPackService {
  static const String _baseUrl = 'https://payments.paypack.rw/api';
  static const String _clientId = '31f74ec6-4b61-11f0-887a-dead131a2dd9';
  static const String _clientSecret =
      'aa8a2b7740bc7e958bec0b4147ba3244da39a3ee5e6b4b0d3255bfef95601890afd80709';

  String? _accessToken;
  DateTime? _tokenExpiryTime;

  // Get access token from PayPack
  Future<String> _getAccessToken() async {
    // Use cached token if still valid
    if (_accessToken != null &&
        _tokenExpiryTime != null &&
        DateTime.now().isBefore(_tokenExpiryTime!)) {
      return _accessToken!;
    }

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/agents/authorize'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'client_id': _clientId,
          'client_secret': _clientSecret,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        _accessToken = data['access'];
        _tokenExpiryTime = DateTime.now().add(
          const Duration(hours: 1),
        ); // adjust if needed

        return _accessToken!;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(
          'Failed to get token: ${error['message'] ?? response.body}',
        );
      }
    } catch (e) {
      throw Exception('Error fetching access token: $e');
    }
  }

  // Process payment through PayPack
  Future<Map<String, dynamic>> processPayment({
    required double amount,
    required String phoneNumber,
  }) async {
    try {
      // Get access token
      final accessToken = await _getAccessToken();

      // Make payment request
      final response = await http.post(
        Uri.parse('$_baseUrl/transactions/cashin'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: jsonEncode({'amount': amount.toInt(), 'number': phoneNumber}),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Payment successful
        return {
          'success': true,
          'transactionId':
              responseData['ref'] ??
              responseData['transaction_id'] ??
              DateTime.now().millisecondsSinceEpoch.toString(),
          'message': 'Payment processed successfully',
          'data': responseData,
        };
      } else {
        // Payment failed
        return {
          'success': false,
          'message': responseData['message'] ?? 'Payment failed',
          'error': responseData,
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
        'error': e.toString(),
      };
    }
  }

  // Process cashout through PayPack
  Future<Map<String, dynamic>> processCashout({
    required double amount,
    required String phoneNumber,
  }) async {
    try {
      // Get access token
      final accessToken = await _getAccessToken();

      // Make cashout request
      final response = await http.post(
        Uri.parse('$_baseUrl/transactions/cashout'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: jsonEncode({'amount': amount.toInt(), 'number': phoneNumber}),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Cashout successful
        return {
          'success': true,
          'transactionId':
              responseData['ref'] ??
              responseData['transaction_id'] ??
              DateTime.now().millisecondsSinceEpoch.toString(),
          'message': 'Cashout processed successfully',
          'data': responseData,
        };
      } else {
        // Cashout failed
        return {
          'success': false,
          'message': responseData['message'] ?? 'Cashout failed',
          'error': responseData,
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
        'error': e.toString(),
      };
    }
  }

  // Check transaction status (optional - for future use)
  Future<Map<String, dynamic>> checkTransactionStatus(
    String transactionId,
  ) async {
    try {
      final accessToken = await _getAccessToken();

      final response = await http.get(
        Uri.parse('$_baseUrl/transactions/$transactionId'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': responseData};
      } else {
        return {
          'success': false,
          'message':
              responseData['message'] ?? 'Failed to check transaction status',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Validate phone number format
  static bool isValidMTNNumber(String phoneNumber) {
    if (phoneNumber.length != 10) return false;
    return phoneNumber.startsWith('078') || phoneNumber.startsWith('079');
  }

  static bool isValidAirtelNumber(String phoneNumber) {
    if (phoneNumber.length != 10) return false;
    return phoneNumber.startsWith('072') || phoneNumber.startsWith('073');
  }

  static bool isValidPhoneNumber(String phoneNumber) {
    return isValidMTNNumber(phoneNumber) || isValidAirtelNumber(phoneNumber);
  }

  // Get network provider from phone number
  static String getNetworkProvider(String phoneNumber) {
    if (isValidMTNNumber(phoneNumber)) return 'MTN';
    if (isValidAirtelNumber(phoneNumber)) return 'Airtel';
    return 'Unknown';
  }
}
