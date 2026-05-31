import 'dart:async';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/cupertino.dart';
import '../../../../../core/constants/app_strings.dart';
import '../../../domain/entities/rtmp_status.dart';

/// AgoraRemoteDatasource is the actual "Worker".
class AgoraRemoteDatasource {
  RtcEngine? _engine; // Main Agora engine instance
  String? _currentRtmpUrl;

  final StreamController<RtmpStatus> _rtmpStatusController =
      StreamController<RtmpStatus>.broadcast();

  Stream<RtmpStatus> get onRtmpStatusChanged => _rtmpStatusController.stream;

  /// Controller to broadcast remote user IDs when they join the channel.
  final StreamController<int> _remoteUserController =
      StreamController<int>.broadcast();

  final StreamController<int> _remoteUserLeftController =
      StreamController<int>.broadcast();

  /// Public stream that exposes the remote user join events.
  Stream<int> get onRemoteUserJoined => _remoteUserController.stream;

  /// Public stream that exposes the remote user leave events.
  Stream<int> get onRemoteUserLeft => _remoteUserLeftController.stream;

  /// Initializes and sets up the Agora Engine.
  Future<void> initialize(String appId) async {
    _engine = createAgoraRtcEngine();
    await _engine!.initialize(RtcEngineContext(appId: appId));

    // Enable video module
    await _engine!.enableVideo();
    await _engine!.enableAudio();

    // Event handler for remote user
    _engine!.registerEventHandler(
      RtcEngineEventHandler(
        onUserJoined: (connection, remoteUid, elapsed) {
          _remoteUserController.add(remoteUid);
        },
        onUserOffline: (connection, remoteUid, reason) {
          _remoteUserLeftController.add(remoteUid);
        },
        onRtmpStreamingStateChanged: (url, state, errCode) {
          debugPrint('🎥 RTMP state changed: state=$state, errorCode=$errCode, url=$url');
          if (state == RtmpStreamPublishState.rtmpStreamPublishStateRunning) {
            _rtmpStatusController.add(RtmpStatus.connected);
          } else if (state == RtmpStreamPublishState.rtmpStreamPublishStateFailure) {
            _rtmpStatusController.add(RtmpStatus.failed);
          } else if (state == RtmpStreamPublishState.rtmpStreamPublishStateIdle) {
            _rtmpStatusController.add(RtmpStatus.idle);
          }
        },
      ),
    );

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
      publishCameraTrack: isHost,
      // Host shares camera
      publishMicrophoneTrack: isHost,
      // Host shares microphone
      autoSubscribeAudio: true,
      // Subscribe to all audio streams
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

  Future<void> startRtmpStream(String rtmpUrl) async {
    if (_engine == null) throw Exception('Engine not initialized');

    // First, try direct push (without transcoding)
    try {
      await _engine!.startRtmpStreamWithoutTranscoding(rtmpUrl);
      _currentRtmpUrl = rtmpUrl;
      return;
    } catch (e) {
      debugPrint('Direct RTMP failed, falling back to transcoding: $e');
    }

    // Fallback: use transcoding with default 640x360 settings
    final transcodingConfig = LiveTranscoding(
      width: 640,
      height: 360,
      videoBitrate: 400,
      videoFramerate: 15,
      lowLatency: false,
      videoGop: 30,
      videoCodecProfile: VideoCodecProfileType.videoCodecProfileBaseline,
      transcodingUsers: [
        TranscodingUser(
          uid: 0,
          x: 0,
          y: 0,
          width: 640,
          height: 360,
          zOrder: 0,
          alpha: 1.0,
          audioChannel: 0,
        ),
      ],
      backgroundColor: 0x000000,
      metadata: '',
    );

    await _engine!.startRtmpStreamWithTranscoding(
        url: rtmpUrl, transcoding: transcodingConfig);
    _currentRtmpUrl = rtmpUrl;
  }

  Future<void> stopRtmpStream() async {
    if (_engine == null) throw Exception('Engine not initialized');
    if (_currentRtmpUrl == null) return; // nothing to stop
    await _engine!.stopRtmpStream(_currentRtmpUrl!);
    _currentRtmpUrl = null;
  }

  Future<void> updateRtmpUrl(String newUrl) async {
    if (_engine == null) throw Exception('Engine not initialized');
    // Stop old stream
    if (_currentRtmpUrl != null) {
      await _engine!.stopRtmpStream(_currentRtmpUrl!);
    }
    // Start new stream
    await _engine!.startRtmpStreamWithoutTranscoding(newUrl);
    _currentRtmpUrl = newUrl;
  }

  /// Frees up resources when the app is closed or the engine is no longer needed.
  void dispose() {
    _engine?.release();
    _engine = null;
    _rtmpStatusController.close();
  }

  /// Getter to expose the engine instance to the UI layer if needed.
  RtcEngine? get engine => _engine;
}
