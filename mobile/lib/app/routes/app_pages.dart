import 'package:flutter/material.dart';

import 'app_routes.dart';
import '../../modules/auth/login_view.dart';
import '../../modules/auth/register_view.dart';
import '../../modules/home/home_view.dart';
import '../../modules/profile/profile_view.dart';
import '../../modules/skill_paths/skill_detail_view.dart';

/// List of all routes in the application.
/// This can be used with GetX GetPages or MaterialApp routes.
class AppPages {
  AppPages._();

  /// Returns a map of routes for MaterialApp
  static Map<String, WidgetBuilder> get routes => {
        AppRoutes.login: (context) => const AuthView(), // AuthView is in login_view.dart
        AppRoutes.register: (context) => const RegisterView(),
        AppRoutes.home: (context) => const HomeView(),
        AppRoutes.profile: (context) => const ProfileView(),
        AppRoutes.skillDetail: (context) => const SkillDetailView(),
      };

  /// Returns the initial route
  static const String initialRoute = AppRoutes.login;
}

