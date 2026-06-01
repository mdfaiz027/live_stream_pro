import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class LiveStreamBackendDataSource {
  final String _baseUrl = dotenv.env['BACKEND_URL'] ?? 'http://localhost:8000/api/live';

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
