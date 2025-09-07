import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orda_customer/commands/base_command.dart';
import 'package:orda_customer/models/user_model.dart';
import 'package:orda_customer/services/auth_service.dart';
import 'package:orda_customer/services/navigation_service.dart';
import 'package:orda_customer/state/user_provider.dart';
import 'package:orda_customer/utils/preferences.dart';
import 'package:orda_customer/views/auth/auth_view.dart';
import 'package:orda_customer/views/index_views/layout_view.dart';
import 'package:nb_utils/nb_utils.dart' show toast;

final authCommandProvider = Provider<AuthCommand>((ref) {
  return AuthCommand(ref);
});

class AuthCommand extends BaseCommand {
  AuthCommand(super.ref);
  final authService = AuthService();

  int _formatPhoneNumber(String phoneNumber) {
    final cleanPhone = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    
    String formattedPhone;
    if (cleanPhone.startsWith('233') && (cleanPhone.length == 12 || cleanPhone.length == 13)) {
      formattedPhone = cleanPhone.substring(3);
      if (formattedPhone.length == 10 && formattedPhone.startsWith('0')) {
        formattedPhone = formattedPhone.substring(1);
      }
    } else if (cleanPhone.startsWith('0') && cleanPhone.length == 10) {
      formattedPhone = cleanPhone.substring(1);
    } else if (cleanPhone.length == 9) {
      formattedPhone = cleanPhone;
    } else {
      formattedPhone = cleanPhone.length > 9 ? cleanPhone.substring(cleanPhone.length - 9) : cleanPhone;
    }
    
    return int.parse(formattedPhone);
  }

  Future<Map<String, dynamic>?> requestOTP(String phoneNumber) async {
    try {
      final formattedPhone = _formatPhoneNumber(phoneNumber);
      final response = await authService.requestOTP(
        phoneNumber: formattedPhone,
      );
      debugPrint('Request OTP response: ${response.toString()}');

      if (response != null && response['status'] == 'success') {
        return response;
      } else {
        return response;
      }
    } catch (e) {
      debugPrint('Request OTP error: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> verifyOTP(String phoneNumber, String otpCode) async {
    try {
      final formattedPhone = _formatPhoneNumber(phoneNumber);
      final response = await authService.verifyOTP(
        phoneNumber: formattedPhone,
        otpCode: otpCode,
      );
      debugPrint('Verify OTP response: ${response.toString()}');

      if (response != null && response['status'] == 'success') {
        if (response['user_exists'] == true) {
          await _handleExistingUserLogin(response);
        }
        return response;
      } else {
        return response;
      }
    } catch (e) {
      debugPrint('Verify OTP error: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> registerNewUser({
    required String email,
    required String firstName,
    required String lastName,
    required String phoneNumber,
  }) async {
    try {
      final formattedPhone = _formatPhoneNumber(phoneNumber);
      final response = await authService.registerUser(
        email: email,
        firstName: firstName,
        lastName: lastName,
        phoneNumber: formattedPhone,
      );
      debugPrint('Register user response: ${response.toString()}');

      if (response != null && response['status'] == 'success') {
        await _handleExistingUserLogin(response);
        return response;
      } else {
        return response;
      }
    } catch (e) {
      debugPrint('Register user error: $e');
      return null;
    }
  }

  Future<void> _handleExistingUserLogin(Map<String, dynamic> response) async {
    final accessToken = response['access_token'];
    final refreshToken = response['refresh_token'];
    final userData = response['user'];

    if (accessToken != null) {
      await saveAuthToken(accessToken);
    }
    if (refreshToken != null) {
      await saveRefreshToken(refreshToken);
    }
    if (userData != null) {
      final user = User.fromJson(userData);
      ref.read(userProvider.notifier).saveUser(user);
    }
  }

  Future<Map<String, dynamic>?> register(String phone, String fullname) async {
    try {
      final response = await authService.register(
        phone: phone,
        fullname: fullname,
      );
      debugPrint('Register response: ${response.toString()}');

      if (response != null && response['status'] == 'success') {
        toast('Verification code sent to your phone');
        return response;
      } else {
        toast(response?['message'] ?? 'Registration failed. Please try again.');
        return null;
      }
    } catch (e) {
      debugPrint('Register error: $e');
      toast('An error occurred. Please try again.');
      return null;
    }
  }

  Future<Map<String, dynamic>?> resendOTP(String phoneNumber) async {
    try {
      final formattedPhone = _formatPhoneNumber(phoneNumber);
      final response = await authService.resendOTP(
        phoneNumber: formattedPhone,
      );
      debugPrint('Resend OTP response: ${response.toString()}');

      if (response != null && response['status'] == 'success') {
        return response;
      } else {
        return response;
      }
    } catch (e) {
      debugPrint('Resend OTP error: $e');
      return null;
    }
  }

  Future<bool> login(String phone, String otp,
      {required BuildContext context}) async {
    try {
      final response = await authService.login(
        phone: phone,
        otp: otp,
      );
      debugPrint('Login response: ${response.toString()}');

      if (response != null && response['status'] == 'success') {
        final data = response['data'];
        if (data != null) {
          await saveAuthToken(data['accessToken'] ?? '');
          await saveRefreshToken(data['refreshToken'] ?? '');

          await fetchUserProfile();

          NavigationService()
              .navigateToScreen(page: const MainLayoutView(), isNewTask: true);

          toast(response['message'] ?? 'Logged in successfully!');
          return true;
        }
      }

      toast(response?['message'] ?? 'Login failed. Please try again.');
      return false;
    } catch (e) {
      debugPrint('Login error: $e');
      toast('An error occurred. Please try again.');
      return false;
    }
  }

  Future<User?> fetchUserProfile() async {
    try {
      final response = await authService.getProfile();
      debugPrint('User profile response: ${response.toString()}');

      if (response != null && response['user'] != null) {
        final userData = response['user'];
        final user = User.fromJson(userData);
        ref.read(userProvider.notifier).saveUser(user);
        return user;
      }
    } catch (e) {
      debugPrint('Fetch user profile error: $e');
    }
    return null;
  }

  Future<void> saveAuthToken(String authToken) async {
    final prefs = await Preferences.getInstance();
    prefs.setValue('authToken', authToken);
  }

  Future<void> saveRefreshToken(String refreshToken) async {
    final prefs = await Preferences.getInstance();
    prefs.setValue('refreshToken', refreshToken);
  }

  Future<void> clearTokens() async {
    final prefs = await Preferences.getInstance();
    prefs.removeValue('authToken');
    prefs.removeValue('refreshToken');
  }

  Future<String?> getAuthToken() async {
    final prefs = await Preferences.getInstance();
    return prefs.getValue('authToken');
  }

  Future<String?> getRefreshToken() async {
    final prefs = await Preferences.getInstance();
    return prefs.getValue('refreshToken');
  }

  Future<void> logout() async {
    toast('Logging you out...');
    try {
      await authService.logout();
      await clearTokens();

      NavigationService().navigateToScreen(
          isNewTask: true,
          page: const AuthView(),
          pageRouteAnimation: PageRouteAnimation.slide);

      toast('You are now logged out');
    } catch (e) {
      debugPrint('Logout error: $e');
      toast('Logout completed');

      await clearTokens();
      NavigationService().navigateToScreen(
          isNewTask: true,
          page: const AuthView(),
          pageRouteAnimation: PageRouteAnimation.slide);
    }
  }

  Future<Map<String, dynamic>?> changePassword(
      String oldPassword, String newPassword) async {
    try {
      final response =
          await authService.changePassword(oldPassword, newPassword);
      debugPrint('Change password response: ${response.toString()}');
      return response;
    } catch (e) {
      debugPrint('Change password error: $e');
      return null;
    }
  }
}