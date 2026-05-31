import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:async';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/repositories/agora_repository.dart';
import '../../domain/entities/rtmp_status.dart';

/// Provider for [AgoraRepository] to keep it accessible via Riverpod's 'ref'.
/// Uses the Service Locator (sl) to fetch the repository instance.
final agoraRepositoryProvider = Provider<AgoraRepository>(
  (ref) => sl<AgoraRepository>(),
);

enum CrossLiveStatus { idle, connecting, connected, failed }

/// Represents the state of the Host during a live stream.
class HostState {
  /// Whether the host is currently live.
  final bool isLive;

  /// Whether an operation (like starting a stream) is in progress.
  final bool isLoading;

  /// Holds an error message if an operation fails.
  final String? errorMessage;

  final CrossLiveStatus crossLiveStatus;
  final String? rtmpUrl; // current RTMP URL

  const HostState({
    this.isLive = false,
    this.isLoading = false,
    this.errorMessage,
    this.crossLiveStatus = CrossLiveStatus.idle,
    this.rtmpUrl, // current RTMP URL
  });

  /// Creates a copy of the current state with updated fields.
  HostState copyWith({
    bool? isLive,
    bool? isLoading,
    String? errorMessage,
    CrossLiveStatus? crossLiveStatus,
    String? rtmpUrl,
  }) {
    return HostState(
      isLive: isLive ?? this.isLive,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      crossLiveStatus: crossLiveStatus ?? this.crossLiveStatus,
      rtmpUrl: rtmpUrl ?? this.rtmpUrl,
    );
  }
}

/// Notifier responsible for managing the [HostState] and interacting with [AgoraRepository].
class HostNotifier extends Notifier<HostState> {
  late final AgoraRepository _repository;
  StreamSubscription<RtmpStatus>? _rtmpSubscription;

  /// Initializes the [HostState] and the [AgoraRepository].
  /// Sets up cleanup logic to dispose of the Agora engine when the provider is destroyed.
  @override
  HostState build() {
    // Initialize repository from service locator
    _repository = sl<AgoraRepository>();

    // Register a cleanup listener to dispose the engine when the notifier is disposed
    ref.onDispose(() {
      _rtmpSubscription?.cancel();
      _repository.stopRtmpStream();
      _repository.disposeEngine();
    });

    return const HostState(); // Initial default state
  }

  /// Handles the logic to start a live stream.
  Future<void> startStream(String channelName) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    // Request necessary permissions before starting the stream
    final cameraStatus = await Permission.camera.request();
    final micStatus = await Permission.microphone.request();

    if (cameraStatus.isGranted && micStatus.isGranted) {
      try {
        // Fetching App ID from .env file
        final appId = dotenv.env['AGORA_APP_ID'] ?? '';

        if (appId.isEmpty) {
          throw AppStrings.agoraAppIdMissing;
        }

        // Initialize engine and join the channel
        await _repository.initializeEngine(appId);
        await _repository.joinChannel(channelName: channelName, isHost: true);

        state = state.copyWith(isLive: true, isLoading: false);
      } catch (e) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: '${AppStrings.failedToStartStream}$e',
        );
      }
    } else {
      // Handle denied permissions
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppStrings.permissionDenied,
      );
    }
  }

  /// Handles the logic to end the current live stream.
  Future<void> endStream() async {
    // Stop cross-live if active
    await stopCrossLive();

    try {
      await _repository.leaveChannel();
      state = state.copyWith(
        isLive: false,
        isLoading: false,
        errorMessage: null,
      );
    } catch (e) {
      // Even if leaving fails, we reset the local state
      state = state.copyWith(
        isLive: false,
        isLoading: false,
        errorMessage: '${AppStrings.errorEndingStream}$e',
      );
    }
  }

  Future<void> startFacebookLive() async {
    if (!state.isLive) {
      state = state.copyWith(errorMessage: 'You must go live first');
      return;
    }

    state = state.copyWith(crossLiveStatus: CrossLiveStatus.connecting, errorMessage: null);

    try {
      await _rtmpSubscription?.cancel();
      _rtmpSubscription = _repository.onRtmpStatusChanged.listen((status) {
        if (status == RtmpStatus.connected) {
          state = state.copyWith(crossLiveStatus: CrossLiveStatus.connected);
        } else if (status == RtmpStatus.failed) {
          state = state.copyWith(
            crossLiveStatus: CrossLiveStatus.failed,
            errorMessage: 'Facebook Live streaming failed',
          );
        } else if (status == RtmpStatus.idle) {
          state = state.copyWith(crossLiveStatus: CrossLiveStatus.idle);
        }
      });

      await _repository.startFacebookLive();
    } catch (e) {
      state = state.copyWith(
        crossLiveStatus: CrossLiveStatus.failed,
        errorMessage: 'Facebook Live failed: $e',
      );
    }
  }

  Future<void> startRestreamLive() async {
    if (!state.isLive) {
      state = state.copyWith(errorMessage: 'You must go live first');
      return;
    }

    state = state.copyWith(
        crossLiveStatus: CrossLiveStatus.connecting, errorMessage: null);

    try {
      await _rtmpSubscription?.cancel();
      _rtmpSubscription = _repository.onRtmpStatusChanged.listen((status) {
        if (status == RtmpStatus.connected) {
          state = state.copyWith(crossLiveStatus: CrossLiveStatus.connected);
        } else if (status == RtmpStatus.failed) {
          state = state.copyWith(
            crossLiveStatus: CrossLiveStatus.failed,
            errorMessage: 'Restream Live streaming failed',
          );
        } else if (status == RtmpStatus.idle) {
          state = state.copyWith(crossLiveStatus: CrossLiveStatus.idle);
        }
      });

      await _repository.startRestreamLive();
    } catch (e) {
      state = state.copyWith(
        crossLiveStatus: CrossLiveStatus.failed,
        errorMessage: 'Restream Live failed: $e',
      );
    }
  }

  Future<void> stopCrossLive() async {
    try {
      await _repository.stopRtmpStream();
    } catch (_) {}
    _rtmpSubscription?.cancel();
    state = state.copyWith(crossLiveStatus: CrossLiveStatus.idle, rtmpUrl: null);
  }
}

/// Global provider for [HostNotifier] to be used in the UI.
final hostStateProvider = NotifierProvider<HostNotifier, HostState>(
  HostNotifier.new,
);
