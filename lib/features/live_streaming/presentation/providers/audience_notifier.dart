import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/repositories/agora_repository.dart';

/// Represents the UI state for an audience member in a live stream.
class AudienceState {
  final bool isJoined; // Whether the user is currently in a channel
  final bool isLoading; // Whether a join/leave operation is in progress
  final int? remoteUid; // The UID of the host (remote user) we are watching
  final String? errorMessage; // Any error message to display in the UI
  final String? channelName; // The name of the channel the user joined

  const AudienceState({
    this.isJoined = false,
    this.isLoading = false,
    this.remoteUid,
    this.errorMessage,
    this.channelName,
  });

  /// Creates a copy of the state with updated fields.
  AudienceState copyWith({
    bool? isJoined,
    bool? isLoading,
    int? remoteUid,
    String? errorMessage,
    String? channelName,
  }) {
    return AudienceState(
      isJoined: isJoined ?? this.isJoined,
      isLoading: isLoading ?? this.isLoading,
      remoteUid: remoteUid, // Note: UID is reset if not provided explicitly
      errorMessage: errorMessage,
      channelName: channelName ?? this.channelName,
    );
  }
}

/// Notifier that manages the logic for an audience member joining a live stream.
class AudienceNotifier extends Notifier<AudienceState> {
  late final AgoraRepository _repository;
  StreamSubscription<int>? _remoteSub;
  StreamSubscription<int>? _remoteLeftSub;

  /// Expose the repository to the UI for AgoraVideoView controller.
  AgoraRepository get repository => _repository;

  @override
  AudienceState build() {
    // Obtain the repository instance from the dependency injection container.
    _repository = sl<AgoraRepository>();

    // Cleanup resources when the provider is destroyed.
    ref.onDispose(() {
      _remoteSub?.cancel();
      _remoteLeftSub?.cancel();
      _repository.disposeEngine();
    });
    
    return const AudienceState();
  }

  /// Joins a specific channel as an audience member.
  /// [channelName] is the ID of the room to join.
  Future<void> joinChannel(String channelName) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    // Request microphone permission (often required by SDK even for audience).
    await Permission.microphone.request();

    try {

      // Fetching App ID from .env file
      final appId = dotenv.env['AGORA_APP_ID'] ?? '';

      if (appId.isEmpty) {
        throw AppStrings.agoraAppIdMissing;
      }
      // 1. Initialize the Agora engine.
      await _repository.initializeEngine(appId);
      
      // 2. Listen for the host (remote user) joining/leaving the channel.
      // We start listening BEFORE joining to ensure we don't miss any events.
      _remoteSub?.cancel();
      _remoteSub = _repository.onRemoteUserJoined.listen((uid) {
        // Update state with the host's UID to render their video.
        state = state.copyWith(remoteUid: uid);
      });

      _remoteLeftSub?.cancel();
      _remoteLeftSub = _repository.onRemoteUserLeft.listen((uid) {
        if (state.remoteUid == uid) {
          state = state.copyWith(remoteUid: null);
        }
      });

      // 3. Fetch token and join the channel with isHost = false.
      final token = await _repository.getAgoraToken(channelName: channelName);
      await _repository.joinChannel(channelName: channelName, isHost: false, token: token);

      state = state.copyWith(isJoined: true, isLoading: false, channelName: channelName);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: 'Join failed: $e');
    }
  }

  /// Leaves the current channel and resets the local state.
  Future<void> leaveChannel() async {
    try {
      await _repository.leaveChannel();
    } catch (_) {
      // Ignore errors during cleanup.
    }
    _remoteSub?.cancel();
    _remoteLeftSub?.cancel();
    state = state.copyWith(isJoined: false, remoteUid: null, channelName: null);
  }
}

/// Global provider for the AudienceNotifier.
final audienceProvider = NotifierProvider<AudienceNotifier, AudienceState>(
  AudienceNotifier.new,
);
