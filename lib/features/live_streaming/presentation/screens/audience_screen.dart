import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/audience_notifier.dart';
import '../widgets/audience_status_banner.dart';

class AudienceScreen extends ConsumerStatefulWidget {
  const AudienceScreen({super.key});

  @override
  ConsumerState<AudienceScreen> createState() => _AudienceScreenState();
}

class _AudienceScreenState extends ConsumerState<AudienceScreen> {
  final TextEditingController _channelController = TextEditingController();

  @override
  void dispose() {
    _channelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final audState = ref.watch(audienceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Join Live Stream')),
      body: Column(
        children: [
          const AudienceStatusBanner(),
          // Video area
          Expanded(
            child: audState.isJoined
                ? (audState.remoteUid != null
                    ? AgoraVideoView(
                        controller: VideoViewController.remote(
                          rtcEngine: ref.read(audienceProvider.notifier).repository.engine!,
                          canvas: VideoCanvas(uid: audState.remoteUid),
                          connection: RtcConnection(channelId: audState.channelName),
                        ),
                      )
                    : const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text('Waiting for host to join...'),
                          ],
                        ),
                      ))
                : Center(
                    child: audState.isLoading
                        ? const CircularProgressIndicator()
                        : const Text('Enter channel name to join'),
                  ),
          ),
          // Error
          if (audState.errorMessage != null)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(audState.errorMessage!, style: const TextStyle(color: Colors.red)),
            ),
          // Controls
          if (!audState.isJoined) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: TextField(
                controller: _channelController,
                decoration: const InputDecoration(
                  labelText: 'Channel Name',
                  hintText: 'Same as host channel',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                final ch = _channelController.text.trim();
                if (ch.isNotEmpty) {
                  ref.read(audienceProvider.notifier).joinChannel(ch);
                }
              },
              icon: const Icon(Icons.login),
              label: const Text('Join Stream'),
            ),
          ] else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('👀 Connected', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 20),
                ElevatedButton.icon(
                  onPressed: () => ref.read(audienceProvider.notifier).leaveChannel(),
                  icon: const Icon(Icons.exit_to_app),
                  label: const Text('Leave'),
                ),
              ],
            ),
          ],
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}