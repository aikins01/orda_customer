import 'package:orda_customer/utils/error_handling.dart';
import 'package:orda_customer/utils/network_utils.dart';

class AuthService {
  final NetworkUtils _networkUtils = NetworkUtils();

  Future<Map<String, dynamic>?> requestOTP({
    required int phoneNumber,
  }) async {
    final body = {
      'phone_number': phoneNumber,
    };

    final response = await _networkUtils.postRequest('/api/auth/v2/phone/request-otp', body);
    return await handleResponse(response);
  }

  Future<Map<String, dynamic>?> verifyOTP({
    required int phoneNumber,
    required String otpCode,
  }) async {
    final body = {
      'phone_number': phoneNumber,
      'otp_code': otpCode,
    };

    final response = await _networkUtils.postRequest('/api/auth/v2/phone/verify-otp', body);
    return await handleResponse(response);
  }

  Future<Map<String, dynamic>?> registerUser({
    required String email,
    required String firstName,
    required String lastName,
    required int phoneNumber,
  }) async {
    final body = {
      'phone_number': phoneNumber,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
    };

    final response = await _networkUtils.postRequest('/api/auth/v2/user/register', body);
    return await handleResponse(response);
  }

  Future<Map<String, dynamic>?> register({
    required String phone,
    required String fullname,
  }) async {
    final body = {
      'phone': phone,
      'fullname': fullname,
    };

    final response = await _networkUtils.postRequest('/auth/register', body);
    return await handleResponse(response);
  }

  Future<Map<String, dynamic>?> login(
      {required String phone, required String otp}) async {
    final body = {
      'phone': phone,
      'otp': otp,
    };

    final response = await _networkUtils.postRequest('/auth/login', body);
    return await handleResponse(response);
  }

  Future<Map<String, dynamic>?> resendOTP({
    required int phoneNumber,
  }) async {
    final body = {
      'phone_number': phoneNumber,
    };

    final response = await _networkUtils.postRequest('/api/auth/v2/phone/request-otp', body);
    return await handleResponse(response);
  }

  Future<Map<String, dynamic>?> getProfile() async {
    final response = await _networkUtils.getRequest('/api/auth/v2/user/profile');
    return await handleResponse(response);
  }

  Future<Map<String, dynamic>?> logout() async {
    final response = await _networkUtils.postRequest('/auth/logout', {});
    return await handleResponse(response);
  }

  Future<Map<String, dynamic>?> changePassword(
      String oldPassword, String newPassword) async {
    final response = await _networkUtils.postRequest(
      '/users/change-password',
      {
        'oldPassword': oldPassword,
        'newPassword': newPassword,
      },
    );

    return await handleResponse(response);
  }
}