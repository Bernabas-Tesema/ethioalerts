import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';

import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';
import '../../core/network/session.dart';

class AuthState {
  const AuthState({this.loading = false, this.phone, this.purpose = 'LOGIN', this.user});
  final bool loading;
  final String? phone;
  final String purpose;
  final Map<String, dynamic>? user;
  bool get isAuthenticated => Session.accessToken?.isNotEmpty == true;

  AuthState copyWith({bool? loading, String? phone, String? purpose, Map<String, dynamic>? user}) =>
      AuthState(
        loading: loading ?? this.loading,
        phone: phone ?? this.phone,
        purpose: purpose ?? this.purpose,
        user: user ?? this.user,
      );
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._ref) : super(AuthState(user: Session.user));
  final Ref _ref;
  Future<void> restoreSession() async => state = AuthState(user: Session.user, phone: Session.user?['phone']?.toString());

  Never _throwApiError(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['message'] != null) {
        final message = data['message'];
        if (message is List && message.isNotEmpty) {
          throw Exception(message.join(', '));
        }
        throw Exception(message.toString());
      }
      switch (error.type) {
        case DioExceptionType.connectionError:
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          throw Exception(
            'connection SocketException: cannot reach ${error.requestOptions.uri}',
          );
        default:
          throw Exception(error.message ?? 'Network request failed');
      }
    }
    throw Exception(error.toString());
  }

  Future<void> requestOtp(String destination, {required String purpose}) async {
    state = state.copyWith(loading: true);
    try {
      await _ref.read(dioProvider).post(ApiEndpoints.otpRequest, data: {'destination': destination, 'purpose': purpose});
      state = state.copyWith(loading: false, phone: destination, purpose: purpose);
    } catch (error) {
      state = state.copyWith(loading: false);
      _throwApiError(error);
    }
  }

  Future<void> register({
    required String fullName,
    required String phone,
    String? fin,
    String? region,
    String? zone,
    String? woreda,
    String? kebele,
  }) async {
    state = state.copyWith(loading: true);
    try {
      await _ref.read(dioProvider).post(ApiEndpoints.register, data: {
        'fullName': fullName,
        'phone': phone,
        if (fin != null && fin.isNotEmpty) 'fin': fin,
        if (region != null && region.isNotEmpty) 'region': region,
        if (zone != null && zone.isNotEmpty) 'zone': zone,
        if (woreda != null && woreda.isNotEmpty) 'woreda': woreda,
        if (kebele != null && kebele.isNotEmpty) 'kebele': kebele,
      });
      state = state.copyWith(
        loading: false,
        phone: phone,
        purpose: 'REGISTER',
      );
    } catch (error) {
      state = state.copyWith(loading: false);
      _throwApiError(error);
    }
  }

  Future<void> verifyOtp(String code) async {
    final phone = state.phone;
    if (phone == null) throw StateError('A phone number is required');
    state = state.copyWith(loading: true);
    try {
      final response = await _ref.read(dioProvider).post(ApiEndpoints.otpVerify, data: {
        'destination': phone,
        'purpose': state.purpose,
        'code': code,
      });
      final data = Map<String, dynamic>.from(response.data as Map);
      final user = Map<String, dynamic>.from(data['user'] as Map);
      await Session.save(
        accessToken: data['accessToken'].toString(),
        refreshToken: data['refreshToken'].toString(),
        user: user,
      );
      state = AuthState(phone: phone, purpose: state.purpose, user: user);
    } catch (error) {
      state = state.copyWith(loading: false);
      _throwApiError(error);
    }
  }

  Future<void> logout() async {
    try {
      await _ref.read(dioProvider).post(ApiEndpoints.logout);
    } finally {
      await Session.clear();
      state = const AuthState();
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) => AuthNotifier(ref));
