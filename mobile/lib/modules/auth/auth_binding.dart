import 'auth_controller.dart';

/// Binding for auth module - handles dependency injection
/// This can be used with GetX or as a simple factory
class AuthBinding {
  AuthBinding._();

  /// Creates and returns an AuthController instance
  static AuthController createController() {
    return AuthController();
  }
}

