import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/env.dart';
import 'api_endpoints.dart';
import 'session.dart';

Dio createDio() {
  final dio = Dio(
    BaseOptions(
      baseUrl: Env.apiBaseUrl,
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 20),
      headers: const {'Accept': 'application/json', 'Content-Type': 'application/json'},
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = Session.accessToken;
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        final request = error.requestOptions;
        if (error.response?.statusCode != 401 ||
            request.extra['retried'] == true ||
            request.path.endsWith(ApiEndpoints.refresh)) {
          return handler.next(error);
        }
        final refreshToken = Session.refreshToken;
        if (refreshToken == null || refreshToken.isEmpty) {
          await Session.clear();
          return handler.next(error);
        }
        try {
          final refreshed = await Dio(
            BaseOptions(
              baseUrl: Env.apiBaseUrl,
              headers: const {'Accept': 'application/json'},
            ),
          ).post(ApiEndpoints.refresh, data: {'refreshToken': refreshToken});
          final data = Map<String, dynamic>.from(refreshed.data as Map);
          final accessToken = data['accessToken']?.toString();
          final nextRefresh = data['refreshToken']?.toString() ?? refreshToken;
          if (accessToken == null || accessToken.isEmpty) {
            throw StateError('Invalid refresh response');
          }
          await Session.save(
            accessToken: accessToken,
            refreshToken: nextRefresh,
            user: data['user'] is Map
                ? Map<String, dynamic>.from(data['user'] as Map)
                : (Session.user ?? {}),
          );
          request.extra['retried'] = true;
          request.headers['Authorization'] = 'Bearer $accessToken';
          final response = await dio.fetch<dynamic>(request);
          return handler.resolve(response);
        } catch (_) {
          await Session.clear();
          return handler.next(error);
        }
      },
    ),
  );

  return dio;
}

final dioProvider = Provider<Dio>((_) => createDio());
