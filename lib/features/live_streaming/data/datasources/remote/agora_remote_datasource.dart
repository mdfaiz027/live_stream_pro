import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/cupertino.dart';
import '../../../../../core/constants/app_strings.dart';

/// AgoraRemoteDatasource is the actual "Worker".
/// It belongs to the Data Layer and communicates directly with the Agora SDK.
class AgoraRemoteDatasource {
  RtcEngine? _engine; // Main Agora engine instance

  /// Initializes and sets up the Agora Engine.
  Future<void> initialize(String appId) async {
    _engine = createAgoraRtcEngine();
    await _engine!.initialize(RtcEngineContext(appId: appId));
    debugPrint(AppStrings.engineInitialized);
  }

  /// Core logic for joining a channel.
  /// [isHost] determines whether the user will stream video or just watch.
  Future<void> join({required String channelName, required bool isHost}) async {
    final options = ChannelMediaOptions(
      // Set role to Broadcaster for host, and Audience for spectators.
      clientRoleType: isHost
          ? ClientRoleType.clientRoleBroadcaster
          : ClientRoleType.clientRoleAudience,
      publishCameraTrack: isHost, // Host shares camera
      publishMicrophoneTrack: isHost, // Host shares microphone
      autoSubscribeAudio: true, // Subscribe to all audio streams
      autoSubscribeVideo: true, // Subscribe to all video streams
    );

    await _engine!.joinChannel(
      token: '', // In production, tokens should be fetched from a secure server
      channelId: channelName,
      uid: 0, // 0 allows Agora to assign a unique ID automatically
      options: options,
    );

    if (isHost) {
      // Host should see their own preview after joining
      await _engine!.startPreview();
    }
  }

  /// Leaves the channel and stops the video preview.
  Future<void> leave() async {
    await _engine?.leaveChannel();
    await _engine?.stopPreview();
  }

  /// Frees up resources when the app is closed or the engine is no longer needed.
  void dispose() {
    _engine?.release();
    _engine = null;
  }

  /// Getter to expose the engine instance to the UI layer if needed.
  RtcEngine? get engine => _engine;
}
