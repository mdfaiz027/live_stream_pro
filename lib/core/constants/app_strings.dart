class AppStrings {
  // App wide
  static const String appName = 'Live Stream Pro';
  
  // Home Screen
  static const String homeTitle = 'Live Streaming';
  static const String goLiveHost = 'Go Live (Host)';
  static const String joinLiveAudience = 'Join Live (Audience)';
  static const String featureComingSoon = 'Live Streaming Feature Coming Soon';

  // Host Screen
  static const String hostScreenTitle = 'Host Live Stream';
  static const String starting = 'Starting...';
  static const String enterChannelName = 'Enter a channel name and tap Go Live';
  static const String channelNameLabel = 'Channel Name';
  static const String channelNameHint = 'e.g., my-live-stream';
  static const String goLiveButton = 'Go Live';
  static const String liveIndicator = '🔴 LIVE';
  static const String endStreamButton = 'End Stream';

  // Errors & Messages
  static const String agoraAppIdMissing = 'Agora App ID is missing. Please check your config.json';
  static const String failedToStartStream = 'Failed to start stream: ';
  static const String permissionDenied = 'Camera & Microphone permissions are required.';
  static const String errorEndingStream = 'Error ending stream: ';
  static const String engineInitialized = 'Agora Engine Initialized';
}
