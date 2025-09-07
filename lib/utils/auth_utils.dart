import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:orda_customer/utils/preferences.dart';

class AuthenticatedHttpClient extends http.BaseClient {
  final http.Client _inner = http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    try {
      final headers = await getAuthHeaders();
      request.headers.addAll(headers);

      return _inner.send(request);
    } catch (e) {
      throw Exception('Failed to send request: $e');
    }
  }

  Future<Map<String, String>> getAuthHeaders() async {
    final headers = {'Content-Type': 'application/json'};

    final prefs = await Preferences.getInstance();
    final token = prefs.getValue('authToken');

    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
      debugPrint('Authentication token found');
    } else {
      debugPrint('Authentication token not found');
    }

    return headers;
  }
}