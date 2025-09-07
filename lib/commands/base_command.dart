import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orda_customer/commands/auth_command.dart';
import 'package:orda_customer/services/navigation_service.dart';
import 'package:orda_customer/utils/preferences.dart';
import 'package:orda_customer/views/auth/auth_view.dart';
import 'package:orda_customer/views/index_views/layout_view.dart';

final baseCommandProvider = Provider<BaseCommand>((ref) {
  return BaseCommand(ref);
});

class BaseCommand {
  final Ref<BaseCommand> ref;
  BaseCommand(this.ref);

  Future<void> initializeApp() async {
    debugPrint('Initializing app');
    final isLoggedIn = await _checkUserLoggedIn();

    if (isLoggedIn) {
      NavigationService().navigateToScreen(
        page: const MainLayoutView(),
        isNewTask: true,
      );
    } else {
      NavigationService().navigateToScreen(
        page: const AuthView(),
        isNewTask: true,
      );
    }
  }

  Future<bool> _checkUserLoggedIn() async {
    debugPrint('Checking user logged in');
    final Preferences prefs = await Preferences.getInstance();
    final String? authToken = prefs.getValue('authToken');

    if (authToken == null || authToken.isEmpty) {
      debugPrint('No auth token found, user not logged in');
      return false;
    } else {
      debugPrint('Auth token found, user logged in');

      try {
        final authCommand = ref.read(authCommandProvider);
        final user = await authCommand.fetchUserProfile();

        if (user != null) {
          debugPrint('User profile fetched successfully');
          return true;
        } else {
          debugPrint('Failed to fetch user profile, token may be invalid');
          return false;
        }
      } catch (e) {
        debugPrint('Error fetching user profile: $e');
        return false;
      }
    }
  }
}
