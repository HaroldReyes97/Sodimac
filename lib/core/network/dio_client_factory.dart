import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter/foundation.dart';

Dio createDio() {
  final cacheStore = MemCacheStore(maxSize: 1048576 * 50);

  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 30),
      headers: const {
        'Accept': 'application/json',
        'User-Agent': 'SodimacApp/1.0',
      },
    ),
  );

  dio.interceptors.add(
    DioCacheInterceptor(
      options: CacheOptions(
        store: cacheStore,
        policy: CachePolicy.request,
        maxStale: const Duration(days: 30),
        priority: CachePriority.normal,
      ),
    ),
  );
  dio.interceptors.add(
    InterceptorsWrapper(
      onResponse: (response, handler) {
        if (kDebugMode) {
          final fromNetwork = response.extra[extraFromNetworkKey];
          final source = fromNetwork == false ? 'CACHE' : 'NETWORK';
          final method = response.requestOptions.method;
          final uri = response.requestOptions.uri;
          debugPrint('[$source] $method $uri');
        }
        handler.next(response);
      },
    ),
  );

  return dio;
}
