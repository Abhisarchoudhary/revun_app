import 'dart:developer';

import 'package:flutter/material.dart';

class NavigationService {
  // static final RouteObserver<ModalRoute<void>> routeObserver =
  //     RouteObserver<ModalRoute<void>>();
  static final MyRouteObserver routeObserver = MyRouteObserver();

  static GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static Future<dynamic> navigateTo(String routeName, {Object? arguments}) =>
      navigatorKey.currentState!.pushNamed(routeName, arguments: arguments);

  // 🆕 Add this method to get the current route name
  static String? get currentRouteName {
    return routeObserver.currentRouteName;
  }

  // Use the observer to get the previous route name
  static String? get previousRouteName => routeObserver.previousRouteName;

  // Use the observer to get the full route stack
  static List<Route<dynamic>> get routeStack => routeObserver.routeStack;

  static Future<dynamic> navigateToReplacement(
    String routeName, {
    dynamic argument,
  }) => navigatorKey.currentState!.pushReplacementNamed(
    routeName,
    arguments: argument,
  );

  static Future<dynamic> navigateToReplacementAndRemove(
    String routeName, {
    dynamic argument,
    String? untilRouteName,
  }) => navigatorKey.currentState!.pushNamedAndRemoveUntil(
    routeName,
    untilRouteName != null
        ? ModalRoute.withName(untilRouteName)
        : (route) => route.isFirst,
    arguments: argument,
  );

  static Future<dynamic> navigateToAndRemoveAll(
    String routeName, {
    dynamic argument,
  }) => navigatorKey.currentState!.pushNamedAndRemoveUntil(
    routeName,
    (route) => false,
    arguments: argument,
  );

  /// Push [routeName] then remove every route above the first one whose name is
  /// NOT in [flowRoutes] — i.e. unwind an entire multi-screen sub-flow back onto
  /// the screen that launched it, then land [routeName] on top. Used to return
  /// to the residence summary after a save, dropping the whole create/edit flow.
  static Future<dynamic> navigateToReplacingFlow(
    String routeName, {
    required Set<String> flowRoutes,
    Object? arguments,
  }) => navigatorKey.currentState!.pushNamedAndRemoveUntil(
    routeName,
    (route) => route.isFirst || !flowRoutes.contains(route.settings.name),
    arguments: arguments,
  );

  static navigatePopUntil(String routeName) => navigatorKey.currentState!
      .popUntil((route) => route.settings.name == routeName);

  static get goBack => navigatorKey.currentState?.pop();

  //back with result
  static Future<T?> goBackWithResult<T>([T? result]) async {
    bool didPop = await navigatorKey.currentState!.maybePop(result);
    return didPop ? result : null;
  }

  static get context => navigatorKey.currentContext;
}

class MyRouteObserver extends RouteObserver<ModalRoute<dynamic>> {
  // Store the full route history
  final List<Route<dynamic>> _routeStack = [];

  // A getter for the current route's name
  String? get currentRouteName =>
      _routeStack.isNotEmpty ? _routeStack.last.settings.name : null;

  // A getter for the previous route's name
  String? get previousRouteName {
    if (_routeStack.length > 1) {
      return _routeStack[_routeStack.length - 2].settings.name;
    }
    return null;
  }

  // A getter for the full route stack (for debugging or advanced logic)
  List<Route<dynamic>> get routeStack => _routeStack;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _routeStack.add(route);
    // Print the full stack for demonstration
    _logRouteStack('didPush');
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (_routeStack.isNotEmpty) {
      _routeStack.removeLast();
    }
    _logRouteStack('didPop');
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    if (_routeStack.isNotEmpty) {
      final index = _routeStack.indexWhere((route) => route == oldRoute);
      if (index != -1 && newRoute != null) {
        _routeStack[index] = newRoute;
      }
    }
    _logRouteStack('didReplace');
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didRemove(route, previousRoute);
    if (_routeStack.isNotEmpty) {
      _routeStack.remove(route);
    }
    _logRouteStack('didRemove');
  }

  void _logRouteStack(String action) {
    log('*********************************************');
    log('--- Navigation Stack Update: $action ---');
    log('*********************************************');
    _routeStack.asMap().forEach((index, route) {
      print('  [$index]: ${route.settings.name ?? 'Unnamed Route'}');
    });
  }
}
