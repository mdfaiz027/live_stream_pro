import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/repositories/agora_repository.dart';

/// Provider for [AgoraRepository] to keep it accessible via Riverpod's 'ref'.
/// Uses the Service Locator (sl) to fetch the repository instance.
final agoraRepositoryProvider = Provider<AgoraRepository>(
  (ref) => sl<AgoraRepository>(),
);

/// Represents the state of the Host during a live stream.
class HostState {
  /// Whether the host is currently live.
  final bool isLive;
  
  /// Whether an operation (like starting a stream) is in progress.
  final bool isLoading;
  
  /// Holds an error message if an operation fails.
  final String? errorMessage;

  const HostState({
    this.isLive = false,
    this.isLoading = false,
    this.errorMessage,
  });

  /// Creates a copy of the current state with updated fields.
  HostState copyWith({bool? isLive, bool? isLoading, String? errorMessage}) {
    return HostState(
      isLive: isLive ?? this.isLive,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

/// Notifier responsible for managing the [HostState] and interacting with [AgoraRepository].
class HostNotifier extends Notifier<HostState> {
  late final AgoraRepository _repository;

  /// Initializes the [HostState] and the [AgoraRepository].
  /// Sets up cleanup logic to dispose of the Agora engine when the provider is destroyed.
  @override
  HostState build() {
    // Initialize repository from service locator
    _repository = sl<AgoraRepository>();

    // Register a cleanup listener to dispose the engine when the notifier is disposed
    ref.onDispose(() {
      _repository.disposeEngine();
    });

    return const HostState(); // Initial default state
  }

  /// Handles the logic to start a live stream.
  /// 
  /// 1. Requests Camera and Microphone permissions.
  /// 2. Fetches Agora App ID from environment variables.
  /// 3. Initializes the Agora Engine and joins the channel as a host.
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
    try {
      await _repository.leaveChannel();
      state = state.copyWith(isLive: false, isLoading: false, errorMessage: null);
    } catch(e) {
      // Even if leaving fails, we reset the local state
      state = state.copyWith(isLive: false, isLoading: false, errorMessage: '${AppStrings.errorEndingStream}$e');
    }
  }
}

/// Global provider for [HostNotifier] to be used in the UI.
final hostProvider = NotifierProvider<HostNotifier, HostState>(HostNotifier.new);
