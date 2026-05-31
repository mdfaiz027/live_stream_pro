import 'package:live_stream_pro/features/live_streaming/data/datasources/remote/agora_remote_datasource.dart';
import 'package:live_stream_pro/features/live_streaming/domain/repositories/agora_repository.dart';
import '../../domain/entities/rtmp_status.dart';

import '../../../../core/config/app_config.dart';

/// AgoraRepositoryImpl is the concrete implementation of the AgoraRepository interface.
/// It bridges the Domain Layer (business rules) and the Data Layer (external SDKs).
/// It coordinates the work by calling the appropriate methods in the Remote Datasource.
class AgoraRepositoryImpl implements AgoraRepository {
  final AgoraRemoteDatasource remoteDataSource;
  final AppConfig appConfig; // add

  AgoraRepositoryImpl({required this.remoteDataSource, required this.appConfig});

  @override
  Future<void> initializeEngine(String appId) async {
    // Delegates the initialization task to the remote datasource.
    await remoteDataSource.initialize(appId);
  }

  @override
  Future<void> joinChannel({
    required String channelName,
    required bool isHost,
  }) async {
    // Passes the channel details and user role to the remote datasource.
    await remoteDataSource.join(channelName: channelName, isHost: isHost);
  }

  @override
  Future<void> leaveChannel() async {
    // Tells the datasource to leave the current channel.
    await remoteDataSource.leave();
  }

  @override
  Future<void> disposeEngine() async {
    // Ensures resources are cleaned up in the datasource.
    remoteDataSource.dispose();
  }

  @override
  Stream<int> get onRemoteUserJoined => remoteDataSource.onRemoteUserJoined;

  @override
  Stream<int> get onRemoteUserLeft => remoteDataSource.onRemoteUserLeft;

  @override
  Future<void> startRtmpStream(String rtmpUrl) => remoteDataSource.startRtmpStream(rtmpUrl);
  @override
  Future<void> stopRtmpStream() => remoteDataSource.stopRtmpStream();
  @override
  Future<void> updateRtmpUrl(String newRtmpUrl) => remoteDataSource.updateRtmpUrl(newRtmpUrl);

  @override
  Stream<RtmpStatus> get onRtmpStatusChanged => remoteDataSource.onRtmpStatusChanged;

  @override
  Future<void> startFacebookLive() async {
    final url = appConfig.facebookRtmpUrl;
    await remoteDataSource.startRtmpStream(url);
  }

  @override
  Future<void> startRestreamLive() async {
    final url = appConfig.restreamRtmpUrl;
    await remoteDataSource.startRtmpStream(url);
  }

  @override
  get engine => remoteDataSource.engine;
}
