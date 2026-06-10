import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart';
import 'dart:async';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/repositories/agora_repository.dart';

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
  final String? platform; // 'facebook' or 'restream'
  final String? channelName;

  const HostState({
    this.isLive = false,
    this.isLoading = false,
    this.errorMessage,
    this.crossLiveStatus = CrossLiveStatus.idle,
    this.platform,
    this.channelName,
  });

  /// Creates a copy of the current state with updated fields.
  HostState copyWith({
    bool? isLive,
    bool? isLoading,
    String? errorMessage,
    CrossLiveStatus? crossLiveStatus,
    String? platform,
    String? channelName,
  }) {
    return HostState(
      isLive: isLive ?? this.isLive,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      crossLiveStatus: crossLiveStatus ?? this.crossLiveStatus,
      platform: platform ?? this.platform,
      channelName: channelName ?? this.channelName,
    );
  }
}

/// Notifier responsible for managing the [HostState] and interacting with [AgoraRepository].
class HostNotifier extends Notifier<HostState> {
  late final AgoraRepository _repository;
  Timer? _statusTimer;

  @override
  HostState build() {
    _repository = sl<AgoraRepository>();

    ref.onDispose(() {
      _statusTimer?.cancel();
      _repository.disposeEngine();
    });

    return const HostState();
  }

  /// Handles the logic to start a live stream.
  Future<void> startStream(String channelName) async {
    state = state.copyWith(isLoading: true, errorMessage: null, channelName: channelName);

    final cameraStatus = await Permission.camera.request();
    final micStatus = await Permission.microphone.request();

    if (cameraStatus.isGranted && micStatus.isGranted) {
      try {
        final appId = dotenv.env['AGORA_APP_ID'] ?? '';
        if (appId.isEmpty) throw AppStrings.agoraAppIdMissing;

        debugPrint('🚀 Initializing Agora Engine...');
        await _repository.initializeEngine(appId);

        debugPrint('📡 Fetching token from backend for channel: $channelName');
        final token = await _repository.getAgoraToken(channelName: channelName);
        debugPrint('✅ Token received: ${token.isNotEmpty ? "SUCCESS" : "EMPTY"}');

        debugPrint('🤝 Joining channel...');
        await _repository.joinChannel(channelName: channelName, isHost: true, token: token);
        debugPrint('✅ Successfully joined channel');

        state = state.copyWith(isLive: true, isLoading: false);
      } catch (e) {
        debugPrint('❌ HostNotifier Error: $e');
        state = state.copyWith(isLoading: false, errorMessage: '${AppStrings.failedToStartStream}$e');
      }
    } else {
      state = state.copyWith(isLoading: false, errorMessage: AppStrings.permissionDenied);
    }
  }

  /// Handles the logic to end the current live stream.
  Future<void> endStream() async {
    if (state.channelName != null) {
      await stopCrossLive();
    }

    try {
      await _repository.leaveChannel();
      state = state.copyWith(isLive: false, isLoading: false, errorMessage: null, channelName: null);
    } catch (e) {
      state = state.copyWith(isLive: false, isLoading: false, errorMessage: '${AppStrings.errorEndingStream}$e');
    }
  }

  Future<void> startFacebookLive() async {
    await _startCrossLive('facebook');
  }

  Future<void> startRestreamLive() async {
    await _startCrossLive('restream');
  }

  Future<void> _startCrossLive(String platform) async {
    if (!state.isLive || state.channelName == null) {
      state = state.copyWith(errorMessage: 'You must go live first');
      return;
    }

    state = state.copyWith(crossLiveStatus: CrossLiveStatus.connecting, errorMessage: null, platform: platform);

    try {
      final uid = _repository.localUid;
      if (uid == null) {
        throw Exception('You are not connected to the channel (UID missing)');
      }

      if (platform == 'facebook') {
        await _repository.startFacebookLive(state.channelName!, uid);
      } else {
        await _repository.startRestreamLive(state.channelName!, uid);
      }
      
      state = state.copyWith(crossLiveStatus: CrossLiveStatus.connected);
      _startStatusPolling();
    } catch (e) {
      state = state.copyWith(crossLiveStatus: CrossLiveStatus.failed, errorMessage: '$platform connection failed: $e');
    }
  }

  Future<void> stopCrossLive() async {
    if (state.channelName == null) return;
    
    try {
      await _repository.stopCrossLive(state.channelName!);
    } catch (_) {}
    
    _statusTimer?.cancel();
    state = state.copyWith(crossLiveStatus: CrossLiveStatus.idle, platform: null);
  }

  void _startStatusPolling() {
    _statusTimer?.cancel();
    _statusTimer = Timer.periodic(const Duration(seconds: 10), (timer) async {
      if (state.channelName == null || state.crossLiveStatus == CrossLiveStatus.idle) {
        timer.cancel();
        return;
      }

      try {
        final status = await _repository.getCrossLiveStatus(state.channelName!);
        if (status == 'connected') {
          state = state.copyWith(crossLiveStatus: CrossLiveStatus.connected);
        } else if (status == 'connecting') {
          state = state.copyWith(crossLiveStatus: CrossLiveStatus.connecting);
        } else if (status == 'failed') {
          state = state.copyWith(crossLiveStatus: CrossLiveStatus.failed);
          timer.cancel();
        }
      } catch (_) {
        // Ignore polling errors
      }
    });
  }
}

/// Global provider for [HostNotifier] to be used in the UI.
final hostStateProvider = NotifierProvider<HostNotifier, HostState>(
  HostNotifier.new,
);
