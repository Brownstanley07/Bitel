import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import 'routes.dart';

class AuthGuard extends GetMiddleware {
  AuthGuard({required this.requiresAuthentication});

  final bool requiresAuthentication;

  @override
  RouteSettings? redirect(String? route) {
    final isAuthenticated = FirebaseAuth.instance.currentUser != null;

    if (requiresAuthentication && !isAuthenticated) {
      return const RouteSettings(name: Routes.onboardScreen);
    }

    return null;
  }
}
