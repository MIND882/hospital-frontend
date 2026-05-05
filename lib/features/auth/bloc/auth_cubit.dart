import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../core/storage/secure_storage.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;
  final SecureStorage _secureStorage;

  AuthCubit({
    required AuthRepository authRepository,
    required SecureStorage secureStorage,
  })  : _authRepository = authRepository,
        _secureStorage = secureStorage,
        super(AuthInitial());

  // ─── Check Existing Session ───────────────────────────────────────────────

  Future<void> checkAuthStatus() async {
    try {
      final token = await _secureStorage.getAccessToken();
      if (token == null) {
        emit(AuthUnauthenticated());
        return;
      }

      final result = await _authRepository.getMe(token);
      result.fold(
        (error) async {
          // ✅ Token invalid/expired — clear karo aur login pe bhejo
          await _secureStorage.clearTokens();
          emit(AuthUnauthenticated());
        },
        (user) async {
          // ✅ Save user ID to storage for later use
          final userId = user['id'] as int?;
          if (userId != null) {
            await _secureStorage.saveUserId(userId);
          }
          emit(AuthAuthenticated(user: user));
        },
      );
    } catch (_) {
      await _secureStorage.clearTokens();
      emit(AuthUnauthenticated());
    }
  }

  // ─── Send OTP ─────────────────────────────────────────────────────────────

  Future<void> sendOtp(String phone) async {
    emit(AuthLoading());
    try {
      final result = await _authRepository.sendOtp(phone);
      result.fold(
        (error) {
          if (error.contains('429') ||
              error.toLowerCase().contains('too many')) {
            emit(AuthRateLimited(error));
          } else {
            emit(AuthError(error));
          }
        },
        (data) => emit(OtpSent(
          phone: phone,
          isNewUser: data['is_new_user'] ?? false,
          expiresInSeconds: data['expires_in_seconds'] ?? 300,
          channels: Map<String, bool>.from(data['channels'] ?? {}),
        )),
      );
    } catch (e) {
      emit(AuthError('Unexpected error. Please try again.'));
    }
  }

  // ─── Resend OTP ───────────────────────────────────────────────────────────

  Future<void> resendOtp(String phone) async {
    emit(AuthLoading());
    try {
      final result = await _authRepository.resendOtp(phone);
      result.fold(
        (error) => emit(AuthError(error)),
        (data) => emit(OtpSent(
          phone: phone,
          isNewUser: data['is_new_user'] ?? false,
          expiresInSeconds: data['expires_in_seconds'] ?? 300,
          channels: Map<String, bool>.from(data['channels'] ?? {}),
        )),
      );
    } catch (e) {
      emit(AuthError('Failed to resend OTP.'));
    }
  }

  // ─── Verify OTP ───────────────────────────────────────────────────────────

  Future<void> verifyOtp(String phone, String otp) async {
    emit(AuthLoading());
    try {
      final result = await _authRepository.verifyOtp(phone, otp);
      result.fold(
        (error) => emit(AuthError(error)),
        (data) async {
          // 🔍 DEBUG - RESPONSE DEKHO
          print("=== VERIFY OTP RESPONSE ===");
          print("Full data: $data");
          print("access_token: ${data['access_token']}");
          print("refresh_token: ${data['refresh_token']}");
          print("user: ${data['user']}");
          print("===========================");

          // Persist tokens
          await _secureStorage.saveTokens(
            accessToken: data['access_token'],
            refreshToken: data['refresh_token'],
          );

          // ✅ Save user ID
          final user = Map<String, dynamic>.from(data['user'] ?? {});
          final userId = user['id'] as int?;
          if (userId != null) {
            await _secureStorage.saveUserId(userId);
          }

          // 🔍 DEBUG - SAVE HUA YA NAHI
          final savedToken = await _secureStorage.getAccessToken();
          print("=== TOKEN SAVED CHECK ===");
          print("Saved token: $savedToken");
          print("=========================");

          final isProfileComplete = user['is_profile_complete'] ?? false;

          emit(OtpVerified(
            accessToken: data['access_token'],
            refreshToken: data['refresh_token'],
            user: user,
            isProfileComplete: isProfileComplete,
          ));
        },
      );
    } catch (e) {
      // 🔍 DEBUG - EXCEPTION DEKHO
      print("=== VERIFY OTP EXCEPTION ===");
      print("Error: $e");
      print("============================");
      emit(AuthError('OTP verification failed. Please try again.'));
    }
  }

  // ─── Complete Profile ─────────────────────────────────────────────────────

  Future<void> completeProfile({
    required String phone,
    required String name,
    int? age,
    String? gender,
    String? bloodGroup,
    String? email,
  }) async {
    emit(AuthLoading());
    try {
      final token = await _secureStorage.getAccessToken();
      if (token == null) {
        emit(AuthError('Session expired. Please login again.'));
        return;
      }

      final result = await _authRepository.completeProfile(
        token: token,
        phone: phone,
        name: name,
        age: age,
        gender: gender,
        bloodGroup: bloodGroup,
        email: email,
      );

      result.fold(
        (error) => emit(AuthError(error)),
        (data) async {
          await _secureStorage.saveTokens(
            accessToken: data['access_token'],
            refreshToken: data['refresh_token'],
          );

          // ✅ Save user ID
          final user = Map<String, dynamic>.from(data['user'] ?? {});
          final userId = user['id'] as int?;
          if (userId != null) {
            await _secureStorage.saveUserId(userId);
          }

          emit(ProfileCompleted(
            accessToken: data['access_token'],
            refreshToken: data['refresh_token'],
            user: user,
          ));
        },
      );
    } catch (e) {
      emit(AuthError('Failed to save profile. Please try again.'));
    }
  }

  // ─── Logout ───────────────────────────────────────────────────────────────

  Future<void> logout() async {
    try {
      final token = await _secureStorage.getAccessToken();
      if (token != null) {
        await _authRepository.logout(token);
      }
    } finally {
      await _secureStorage.clearTokens();
      await _secureStorage.clearUserId();
      emit(AuthUnauthenticated());
    }
  }

  // ─── Refresh Token ────────────────────────────────────────────────────────

  Future<bool> refreshToken() async {
    try {
      final refreshTokenValue = await _secureStorage.getRefreshToken();
      if (refreshTokenValue == null) return false;

      final result = await _authRepository.refreshToken(refreshTokenValue);

      return await result.fold(
        (_) async => false,
        (data) async {
          await _secureStorage.saveTokens(
            accessToken: data['access_token'],
            refreshToken: refreshTokenValue,
          );
          return true;
        },
      );
    } catch (_) {
      return false;
    }
  }
}
