import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orda_customer/models/user_model.dart';
import 'package:orda_customer/utils/preferences.dart';

final userProvider = StateNotifierProvider<UserNotifier, UserState>((ref) {
  return UserNotifier();
});

class UserNotifier extends StateNotifier<UserState> {
  static UserNotifier? _instance;

  UserNotifier() : super(UserState()) {
    _instance = this;
  }

  static UserNotifier get instance {
    assert(_instance != null, 'UserNotifier has not been initialized');
    return _instance!;
  }

  Future<void> refreshUser() async {
    final prefs = await Preferences.getInstance();
    final user = prefs.getValue('user');
    state = UserState(user: user);
  }

  Future<void> saveUser(User user) async {
    final prefs = await Preferences.getInstance();
    prefs.setValue('user', user);
    state = UserState(user: user);
  }

  void clearUser() async {
    final prefs = await Preferences.getInstance();
    prefs.removeValue('user');
    state = UserState();
  }
}

class UserState {
  User? user;
  UserState({this.user});
}