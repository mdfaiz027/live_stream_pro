import 'dart:async';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/cupertino.dart';
import '../../../../../core/constants/app_strings.dart';

/// AgoraRemoteDatasource is the actual "Worker".
class AgoraRemoteDatasource {
  RtcEngine? _engine; // Main Agora engine instance
  int? _localUid;
  Completer<int>? _joinCompleter;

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
        onJoinChannelSuccess: (connection, elapsed) {
          debugPrint('✅ onJoinChannelSuccess: connection=${connection.toJson()}');
          final uid = connection.localUid;
          debugPrint('📍 Local UID: $uid');
          if (uid != null) {
            _localUid = uid;
            if (_joinCompleter != null && !_joinCompleter!.isCompleted) {
              _joinCompleter!.complete(uid);
            }
          } else {
            if (_joinCompleter != null && !_joinCompleter!.isCompleted) {
              _joinCompleter!.completeError('Join success but UID is null');
            }
          }
        },
        onError: (err, msg) {
          debugPrint('❌ onError: err=$err, msg=$msg');
          if (_joinCompleter != null && !_joinCompleter!.isCompleted) {
            _joinCompleter!.completeError(msg);
          }
        },
        onConnectionStateChanged: (connection, state, reason) {
          debugPrint('🔗 onConnectionStateChanged: state=$state, reason=$reason');
        },
        onUserJoined: (connection, remoteUid, elapsed) {
          _remoteUserController.add(remoteUid);
        },
        onUserOffline: (connection, remoteUid, reason) {
          _remoteUserLeftController.add(remoteUid);
        },
      ),
    );

    debugPrint(AppStrings.engineInitialized);
  }

  /// Core logic for joining a channel.
  /// [isHost] determines whether the user will stream video or just watch.
  Future<void> join({required String channelName, required bool isHost, String? token}) async {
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

    _joinCompleter = Completer<int>();

    await _engine!.joinChannel(
      token: token ?? '', // Use provided token or empty string
      channelId: channelName,
      uid: 0, // 0 allows Agora to assign a unique ID automatically
      options: options,
    );

    if (isHost) {
      // Host should see their own preview after joining
      await _engine!.startPreview();
    }

    // Wait for the actual join success to ensure localUid is set
    await _joinCompleter!.future.timeout(const Duration(seconds: 10));
  }

  /// Leaves the channel and stops the video preview.
  Future<void> leave() async {
    await _engine?.leaveChannel();
    await _engine?.stopPreview();
    _localUid = null;
  }

  /// Frees up resources when the app is closed or the engine is no longer needed.
  void dispose() {
    _engine?.release();
    _engine = null;
  }

  /// Getter to expose the engine instance to the UI layer if needed.
  RtcEngine? get engine => _engine;

  int? get localUid => _localUid;
}
