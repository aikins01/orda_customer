import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orda_customer/state/user_provider.dart';
import 'package:orda_customer/utils/constants.dart';

enum PageRouteAnimation { fade, scale, rotate, slide, slideBottomTop }

PageRouteAnimation? pageRouteAnimationGlobal;

class NavigationService {
  static final NavigationService _instance = NavigationService._internal();
  NavigationService._internal();

  factory NavigationService() => _instance;

  final GlobalKey<NavigatorState> navigationKey = GlobalKey<NavigatorState>();
  final ValueNotifier<int> currentTabIndex = ValueNotifier<int>(0);

  void changeTab(int index) {
    currentTabIndex.value = index;
    debugPrint('changeTab $index');
  }

  dynamic goBack([dynamic popValue]) {
    return navigationKey.currentState?.pop(popValue);
  }

  bool _isUserAuthenticated(WidgetRef ref) {
    final user = ref.read(userProvider).user;
    return user != null;
  }

  void navigateToScreenWithAuth(WidgetRef ref, {required Widget page}) {
    if (_isUserAuthenticated(ref)) {
      navigateToScreen(page: page);
    } else {
      navigateToScreen(page: page);
    }
  }

  Future<dynamic> navigateToScreen(
      {bool isNewTask = false,
      PageRouteAnimation? pageRouteAnimation,
      Duration? duration,
      required Widget page}) async {
    if (isNewTask) {
      return await navigationKey.currentState?.pushAndRemoveUntil(
        buildPageRoute(
            page, pageRouteAnimation ?? pageRouteAnimationGlobal, duration),
        (route) => false,
      );
    } else {
      return await navigationKey.currentState?.push(
        buildPageRoute(
            page, pageRouteAnimation ?? pageRouteAnimationGlobal, duration),
      );
    }
  }

  Future<dynamic> replaceScreen(Widget page, {arguments}) async =>
      navigationKey.currentState?.pushReplacement(
        MaterialPageRoute(
          builder: (_) => page,
        ),
      );

  void popToFirst() =>
      navigationKey.currentState?.popUntil((route) => route.isFirst);

  Route<T> buildPageRoute<T>(
    Widget child,
    PageRouteAnimation? pageRouteAnimation,
    Duration? duration,
  ) {
    if (pageRouteAnimation != null) {
      if (pageRouteAnimation == PageRouteAnimation.fade) {
        return PageRouteBuilder(
          pageBuilder: (c, a1, a2) => child,
          transitionsBuilder: (c, anim, a2, child) {
            return FadeTransition(opacity: anim, child: child);
          },
          transitionDuration: duration ?? kPageRouteTransitionDurationGlobal,
        );
      } else if (pageRouteAnimation == PageRouteAnimation.rotate) {
        return PageRouteBuilder(
          pageBuilder: (c, a1, a2) => child,
          transitionsBuilder: (c, anim, a2, child) {
            return RotationTransition(
                turns: ReverseAnimation(anim), child: child);
          },
          transitionDuration: duration ?? kPageRouteTransitionDurationGlobal,
        );
      } else if (pageRouteAnimation == PageRouteAnimation.scale) {
        return PageRouteBuilder(
          pageBuilder: (c, a1, a2) => child,
          transitionsBuilder: (c, anim, a2, child) {
            return ScaleTransition(scale: anim, child: child);
          },
          transitionDuration: duration ?? kPageRouteTransitionDurationGlobal,
        );
      } else if (pageRouteAnimation == PageRouteAnimation.slide) {
        return PageRouteBuilder(
          pageBuilder: (c, a1, a2) => child,
          transitionsBuilder: (c, anim, a2, child) {
            return SlideTransition(
              position: Tween(
                begin: const Offset(1.0, 0.0),
                end: const Offset(0.0, 0.0),
              ).animate(anim),
              child: child,
            );
          },
          transitionDuration: duration ?? kPageRouteTransitionDurationGlobal,
        );
      } else if (pageRouteAnimation == PageRouteAnimation.slideBottomTop) {
        return PageRouteBuilder(
          pageBuilder: (c, a1, a2) => child,
          transitionsBuilder: (c, anim, a2, child) {
            return SlideTransition(
              position: Tween(
                begin: const Offset(0.0, 1.0),
                end: const Offset(0.0, 0.0),
              ).animate(anim),
              child: child,
            );
          },
          transitionDuration: duration ?? kPageRouteTransitionDurationGlobal,
        );
      }
    }
    return MaterialPageRoute<T>(builder: (_) => child);
  }
}