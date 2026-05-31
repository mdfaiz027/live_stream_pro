import '../entities/rtmp_status.dart';

/// AgoraRepository acts as a "Contract" or "Interface".
/// It only defines the method signatures without any implementation details.
/// This is part of the Domain Layer, defining the business rules for live streaming.
abstract class AgoraRepository {
  /// Requirement to initialize the Agora engine.
  Future<void> initializeEngine(String appId);
  
  /// Requirement to join a channel as either a Host or an Audience member.
  Future<void> joinChannel({required String channelName, required bool isHost});
  
  /// Requirement to leave the current channel.
  Future<void> leaveChannel();
  
  /// Requirement to clean up resources and dispose of the engine.
  Future<void> disposeEngine();

  // Stream for remote user to join (UID)
  Stream<int> get onRemoteUserJoined;

  // Stream for remote user to leave (UID)
  Stream<int> get onRemoteUserLeft;

  // RTMP methods
  Future<void> startRtmpStream(String rtmpUrl);
  Future<void> stopRtmpStream();
  Future<void> updateRtmpUrl(String newRtmpUrl);
  Future<void> startFacebookLive();
  Future<void> startRestreamLive();
  Stream<RtmpStatus> get onRtmpStatusChanged;
  /// Returns the current RtcEngine instance.
  dynamic get engine;
}
