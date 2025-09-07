import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart';
import 'package:orda_customer/utils/config.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'auth_utils.dart';
import 'error_handling.dart';

class NetworkUtils {
  static final NetworkUtils _instance = NetworkUtils._internal();

  factory NetworkUtils() {
    return _instance;
  }

  NetworkUtils._internal();

  final AuthenticatedHttpClient _client = AuthenticatedHttpClient();

  Future<dynamic> postRequest(String endPoint, dynamic body,
      {String baseUrl = baseURL}) async {
    try {
      await ensureNetworkAvailable();

      final String url = "$baseUrl$endPoint";

      debugPrint('URL: $url');
      debugPrint('Request: $body');
      final Response response = await _client.post(
        Uri.parse(url),
        body: jsonEncode(body),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: timeoutDuration),
          onTimeout: (() => throw "request timeout. try again"));
      debugPrint('Status: ${response.statusCode} $url $body');
      debugPrint(response.body);
      debugPrint(response.runtimeType.toString());
      return handleResponse(response);
    } catch (e) {
      return handleError(e);
    }
  }

  Future<dynamic> getRequest(String endPoint,
      {String baseUrl = baseURL}) async {
    try {
      await ensureNetworkAvailable();

      final String url = "$baseUrl$endPoint";

      debugPrint('GET URL: $url');

      final Response response = await _client.get(Uri.parse(url)).timeout(
          const Duration(seconds: timeoutDuration),
          onTimeout: (() => throw "Please try again"));
      debugPrint(response.body.toString());
      return handleResponse(response);
    } catch (e) {
      return handleError(e);
    }
  }

  Future<dynamic> deleteRequest(String endPoint,
      {String baseUrl = baseURL}) async {
    try {
      await ensureNetworkAvailable();

      final String url = "$baseUrl$endPoint";

      debugPrint('DELETE URL: $url');

      final Response response = await _client.delete(Uri.parse(url)).timeout(
          const Duration(seconds: timeoutDuration),
          onTimeout: (() => throw "Please try again"));
      debugPrint(response.body.toString());
      return handleResponse(response);
    } catch (e) {
      return handleError(e);
    }
  }

  Future<void> ensureNetworkAvailable() async {
    if (!await isNetworkAvailable()) {
      throw 'No internet connection';
    }
  }

  Future<bool> isNetworkAvailable() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult.first != ConnectivityResult.none;
  }
}