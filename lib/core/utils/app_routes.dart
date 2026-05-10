import 'package:flutter/material.dart';

/// App-wide route definitions
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String mainMenu = '/menu';
  static const String game = '/game';
  static const String garage = '/garage';
  static const String leaderboard = '/leaderboard';
  static const String settings = '/settings';
  static const String dailyReward = '/daily-reward';
}

/// Custom page transitions
class NeonPageRoute<T> extends PageRoute<T> {
  final Widget child;

  NeonPageRoute({required this.child});

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 500);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
      child: child,
    );
  }
}

class SlideUpPageRoute<T> extends PageRoute<T> {
  final Widget child;

  SlideUpPageRoute({required this.child});

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 400);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 1),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
      child: child,
    );
  }
}
