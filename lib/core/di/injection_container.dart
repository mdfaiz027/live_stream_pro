import 'package:get_it/get_it.dart';
import 'package:live_stream_pro/features/live_streaming/data/datasources/remote/agora_remote_datasource.dart';
import 'package:live_stream_pro/features/live_streaming/data/datasources/remote/backend/live_stream_backend_datasource.dart';
import 'package:live_stream_pro/features/live_streaming/data/repositories/agora_repository_impl.dart';
import 'package:live_stream_pro/features/live_streaming/domain/repositories/agora_repository.dart';

import '../config/app_config.dart';

/// Service Locator instance. 
/// 'sl' stands for Service Locator and is used to access registered dependencies.
final sl = GetIt.instance;

/// setup() initializes the dependency injection container.
/// This should be called in main.dart before the app starts.
void setup() {
  // AppConfig (singleton)
  sl.registerLazySingleton<AppConfig>(() => AppConfig.instance);

  // --- Features - Live Streaming ---

  // Remote Data source: The actual implementation that talks to Agora.
  sl.registerLazySingleton<AgoraRemoteDatasource>(
    () => AgoraRemoteDatasource(),
  );

  // Backend Data source: For Cloud Media Push REST API
  sl.registerLazySingleton<LiveStreamBackendDataSource>(
    () => LiveStreamBackendDataSource(),
  );

  // Repository: The bridge between Domain and Data layers.
  sl.registerLazySingleton<AgoraRepository>(
    () => AgoraRepositoryImpl(
      remoteDataSource: sl(),
      backendDataSource: sl(),
      appConfig: sl(),
    ),
  );
}
