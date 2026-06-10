/// AgoraRepository acts as a "Contract" or "Interface".
/// It only defines the method signatures without any implementation details.
/// This is part of the Domain Layer, defining the business rules for live streaming.
abstract class AgoraRepository {
  /// Requirement to initialize the Agora engine.
  Future<void> initializeEngine(String appId);

  Future<String> getAgoraToken({required String channelName, int uid = 0});

  /// Requirement to join a channel as either a Host or an Audience member.
  Future<void> joinChannel({required String channelName, required bool isHost, String? token});
  
  /// Requirement to leave the current channel.
  Future<void> leaveChannel();
  
  /// Requirement to clean up resources and dispose of the engine.
  Future<void> disposeEngine();

  // Stream for remote user to join (UID)
  Stream<int> get onRemoteUserJoined;

  // Stream for remote user to leave (UID)
  Stream<int> get onRemoteUserLeft;

  // RTMP methods (Migrated to Backend REST API)
  Future<void> startFacebookLive(String channelName, int hostUid);
  Future<void> startRestreamLive(String channelName, int hostUid);
  Future<void> stopCrossLive(String channelName);
  
  // Status check
  Future<String> getCrossLiveStatus(String channelName);

  /// Returns the current RtcEngine instance.
  dynamic get engine;

  int? get localUid;
}
