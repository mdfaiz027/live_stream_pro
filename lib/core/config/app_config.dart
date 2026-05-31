import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  final String fbRtmpBaseUrl;
  final String fbStreamKey;
  final String restreamRtmpBaseUrl;
  final String restreamStreamKey;

  AppConfig._({
    required this.fbRtmpBaseUrl,
    required this.fbStreamKey,
    required this.restreamRtmpBaseUrl,
    required this.restreamStreamKey,
  });

  static AppConfig? _instance;

  static AppConfig get instance {
    _instance ??= AppConfig._(
      fbRtmpBaseUrl: dotenv.env['FB_RTMP_URL'] ?? '',
      fbStreamKey: dotenv.env['FB_STREAM_KEY'] ?? '',
      restreamRtmpBaseUrl: dotenv.env['RESTREAM_RTMP_URL'] ?? '',
      restreamStreamKey: dotenv.env['RESTREAM_STREAM_KEY'] ?? '',
    );
    return _instance!;
  }

  String get facebookRtmpUrl => '$fbRtmpBaseUrl$fbStreamKey';
  String get restreamRtmpUrl => '$restreamRtmpBaseUrl/$restreamStreamKey';
}
