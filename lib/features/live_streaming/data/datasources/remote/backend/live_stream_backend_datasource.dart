import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class LiveStreamBackendDataSource {
  String get _baseUrl {
    final envUrl = dotenv.env['BACKEND_URL'];
    if (envUrl != null && envUrl.isNotEmpty) {
      return envUrl;
    }

    // Default fallback based on platform
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:8000/api/live';
    }
    return 'http://localhost:8000/api/live';
  }

  Future<String> getAgoraToken({required String channelName, int uid = 0}) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/token?channel_name=$channelName&uid=$uid'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['token'] ?? '';
    } else {
      final data = jsonDecode(response.body);
      throw Exception(data['error'] ?? 'Failed to fetch token');
    }
  }

  Future<void> startMediaPush({
    required String channelName,
    required String rtmpUrl,
    required int uid,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/start-stream'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'channel_name': channelName,
        'rtmp_url': rtmpUrl,
        'uid': uid,
      }),
    );

    if (response.statusCode != 200) {
      final data = jsonDecode(response.body);
      throw Exception(data['error'] ?? 'Failed to start media push');
    }
  }

  Future<void> stopMediaPush({required String channelName}) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/stop-stream'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'channel_name': channelName}),
    );

    if (response.statusCode != 200) {
      final data = jsonDecode(response.body);
      throw Exception(data['error'] ?? 'Failed to stop media push');
    }
  }

  Future<String> getStreamStatus(String channelName) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/status/$channelName'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      // Simplify the complex Agora response to a string for UI
      return data['status'] ?? 'idle';
    }
    return 'unknown';
  }
}
