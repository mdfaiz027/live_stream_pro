import 'package:live_stream_pro/features/live_streaming/data/datasources/remote/agora_remote_datasource.dart';
import 'package:live_stream_pro/features/live_streaming/domain/repositories/agora_repository.dart';

/// AgoraRepositoryImpl is the concrete implementation of the AgoraRepository interface.
/// It bridges the Domain Layer (business rules) and the Data Layer (external SDKs).
/// It coordinates the work by calling the appropriate methods in the Remote Datasource.
class AgoraRepositoryImpl implements AgoraRepository {
  final AgoraRemoteDatasource remoteDatasource;
  
  AgoraRepositoryImpl({required this.remoteDatasource});
  
  @override
  Future<void> initializeEngine(String appId) async {
    // Delegates the initialization task to the remote datasource.
    await remoteDatasource.initialize(appId);
  }

  @override
  Future<void> joinChannel({
    required String channelName,
    required bool isHost,
  }) async {
    // Passes the channel details and user role to the remote datasource.
    await remoteDatasource.join(channelName: channelName, isHost: isHost);
  }

  @override
  Future<void> leaveChannel() async {
    // Tells the datasource to leave the current channel.
    await remoteDatasource.leave();
  }

  @override
  Future<void> disposeEngine() async {
    // Ensures resources are cleaned up in the datasource.
    remoteDatasource.dispose();
  }

  @override
  Stream<int> get onRemoteUserJoined => remoteDatasource.onRemoteUserJoined;

  @override
  Stream<int> get onRemoteUserLeft => remoteDatasource.onRemoteUserLeft;

  @override
  get engine => remoteDatasource.engine;
}
