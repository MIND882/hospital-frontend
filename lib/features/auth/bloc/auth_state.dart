part of 'auth_cubit.dart';

abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class OtpSent extends AuthState {
  final String phone;
  final bool isNewUser;
  final int expiresInSeconds;
  final Map<String, bool> channels;

  OtpSent({
    required this.phone,
    required this.isNewUser,
    required this.expiresInSeconds,
    required this.channels,
  });
}

class OtpVerified extends AuthState {
  final String accessToken;
  final String refreshToken;
  final Map<String, dynamic> user;
  final bool isProfileComplete;

  OtpVerified({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
    required this.isProfileComplete,
  });
}

class ProfileCompleted extends AuthState {
  final String accessToken;
  final String refreshToken;
  final Map<String, dynamic> user;

  ProfileCompleted({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });
}

class AuthAuthenticated extends AuthState {
  final Map<String, dynamic> user;
  AuthAuthenticated({required this.user});
}

class AuthUnauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}

class AuthRateLimited extends AuthState {
  final String message;
  AuthRateLimited(this.message);
}