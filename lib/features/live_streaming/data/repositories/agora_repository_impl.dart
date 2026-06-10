import 'package:live_stream_pro/features/live_streaming/data/datasources/remote/agora_remote_datasource.dart';
import 'package:live_stream_pro/features/live_streaming/data/datasources/remote/backend/live_stream_backend_datasource.dart';
import 'package:live_stream_pro/features/live_streaming/domain/repositories/agora_repository.dart';

import '../../../../core/config/app_config.dart';

class AgoraRepositoryImpl implements AgoraRepository {
  final AgoraRemoteDatasource remoteDataSource;
  final LiveStreamBackendDataSource backendDataSource;
  final AppConfig appConfig;

  AgoraRepositoryImpl({
    required this.remoteDataSource,
    required this.backendDataSource,
    required this.appConfig,
  });

  @override
  Future<void> initializeEngine(String appId) async {
    await remoteDataSource.initialize(appId);
  }

  @override
  Future<String> getAgoraToken({required String channelName, int uid = 0}) async {
    return await backendDataSource.getAgoraToken(channelName: channelName, uid: uid);
  }

  @override
  Future<void> joinChannel({
    required String channelName,
    required bool isHost,
    String? token,
  }) async {
    await remoteDataSource.join(
      channelName: channelName,
      isHost: isHost,
      token: token,
    );
  }

  @override
  Future<void> leaveChannel() async {
    await remoteDataSource.leave();
  }

  @override
  Future<void> disposeEngine() async {
    remoteDataSource.dispose();
  }

  @override
  Stream<int> get onRemoteUserJoined => remoteDataSource.onRemoteUserJoined;

  @override
  Stream<int> get onRemoteUserLeft => remoteDataSource.onRemoteUserLeft;

  @override
  Future<void> startFacebookLive(String channelName, int hostUid) async {
    await backendDataSource.startMediaPush(
      channelName: channelName,
      rtmpUrl: appConfig.facebookRtmpUrl,
      uid: hostUid,
    );
  }

  @override
  Future<void> startRestreamLive(String channelName, int hostUid) async {
    await backendDataSource.startMediaPush(
      channelName: channelName,
      rtmpUrl: appConfig.restreamRtmpUrl,
      uid: hostUid,
    );
  }

  @override
  Future<void> stopCrossLive(String channelName) async {
    await backendDataSource.stopMediaPush(channelName: channelName);
  }

  @override
  Future<String> getCrossLiveStatus(String channelName) async {
    return await backendDataSource.getStreamStatus(channelName);
  }

  @override
  get engine => remoteDataSource.engine;

  @override
  int? get localUid => remoteDataSource.localUid;
}
