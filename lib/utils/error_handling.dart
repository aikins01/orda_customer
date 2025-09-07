import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:orda_customer/state/user_provider.dart';
import 'package:orda_customer/utils/preferences.dart';
import 'package:nb_utils/nb_utils.dart';
import 'network_utils.dart';

Future<dynamic> handleError(dynamic error) async {
  if (error is SocketException || !await NetworkUtils().isNetworkAvailable()) {
    return 'No internet connection';
  } else if (error is TimeoutException) {
    return 'Request timed out. Please try again.';
  } else if (error is Response) {
    final statusCode = error.statusCode;
    if (statusCode == 405) {
      final Preferences prefs = await Preferences.getInstance();
      prefs.clear();
      UserNotifier.instance.clearUser();
      return 'Unauthorized request. Please login again.';
    }
  } else {
    return 'An unexpected error occurred: $error';
  }
}

Future<dynamic> handleResponse(dynamic response) async {
  if (response is Response) {
    final statusCode = response.statusCode;
    if (statusCode >= 200 && statusCode < 300) {
      try {
        return jsonDecode(response.body);
      } catch (_) {
        throw 'Invalid JSON response: ${response.body}';
      }
    } else if (statusCode == 405 || statusCode == 401) {
      final Preferences prefs = await Preferences.getInstance();
      prefs.clear();
      UserNotifier.instance.clearUser();
      toast('Unauthorized request. Please login again.');
    } else {
      try {
        final errorData = jsonDecode(response.body);
        throw errorData;
      } catch (e) {
        debugPrint(e.toString());
        throw 'Please try again';
      }
    }
  } else if (response is String) {
    if (response.isEmpty) {
      throw 'Empty response';
    }

    debugPrint(response);

    return jsonDecode(response);
  }
  if (response is Map<String, dynamic> || response is List) {
    return response;
  } else {
    debugPrint(response.toString());
  }
}