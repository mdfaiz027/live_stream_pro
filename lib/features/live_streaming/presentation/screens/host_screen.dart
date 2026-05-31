import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../providers/host_notifier.dart';

class HostScreen extends ConsumerStatefulWidget {
  const HostScreen({super.key});

  @override
  ConsumerState<HostScreen> createState() => _HostScreenState();
}

class _HostScreenState extends ConsumerState<HostScreen> {
  final TextEditingController _channelController = TextEditingController();
  String? _selectedPlatform;

  @override
  void dispose() {
    _channelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hostState = ref.watch(hostStateProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.hostScreenTitle)),
      body: Column(
        children: [
          // Local video area
          Expanded(
            child: hostState.isLive
                ? AgoraVideoView(
                    controller: VideoViewController(
                      rtcEngine: ref.read(agoraRepositoryProvider).engine,
                      canvas: const VideoCanvas(uid: 0),
                    ),
                  )
                : Center(
                    child: hostState.isLoading
                        ? const Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(),
                              SizedBox(height: 16),
                              Text(AppStrings.starting),
                            ],
                          )
                        : const Text(
                            AppStrings.enterChannelName,
                            style: TextStyle(fontSize: 16),
                          ),
                  ),
          ),
          // Error message
          if (hostState.errorMessage != null)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                hostState.errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          // Controls
          if (!hostState.isLive) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: TextField(
                controller: _channelController,
                decoration: const InputDecoration(
                  labelText: AppStrings.channelNameLabel,
                  hintText: AppStrings.channelNameHint,
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                final channel = _channelController.text.trim();
                if (channel.isNotEmpty) {
                  ref.read(hostStateProvider.notifier).startStream(channel);
                }
              },
              icon: const Icon(Icons.live_tv),
              label: const Text(AppStrings.goLiveButton),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
              ),
            ),
          ] else ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedPlatform,
                      hint: const Text('Select Platform'),
                      items: const [
                        DropdownMenuItem(
                          value: 'facebook',
                          child: Text('Facebook Live'),
                        ),
                        DropdownMenuItem(
                          value: 'restream',
                          child: Text('Restream'),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedPlatform = value;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (hostState.crossLiveStatus == CrossLiveStatus.connected)
                    ElevatedButton(
                      onPressed: () =>
                          ref.read(hostStateProvider.notifier).stopCrossLive(),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange),
                      child: const Text('Stop'),
                    )
                  else
                    ElevatedButton(
                      onPressed: _selectedPlatform != null
                          ? () {
                              if (_selectedPlatform == 'facebook') {
                                ref
                                    .read(hostStateProvider.notifier)
                                    .startFacebookLive();
                              } else if (_selectedPlatform == 'restream') {
                                ref
                                    .read(hostStateProvider.notifier)
                                    .startRestreamLive();
                              }
                            }
                          : null,
                      style:
                          ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                      child: const Text('Start'),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            _buildCrossLiveStatus(hostState.crossLiveStatus),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  AppStrings.liveIndicator,
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    ref.read(hostStateProvider.notifier).endStream();
                  },
                  icon: const Icon(Icons.stop),
                  label: const Text(AppStrings.endStreamButton),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[800],
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildCrossLiveStatus(CrossLiveStatus status) {
    final platformName = _selectedPlatform == 'facebook' ? 'Facebook' : 'Restream';
    switch (status) {
      case CrossLiveStatus.idle:
        return Text('$platformName: Not started');
      case CrossLiveStatus.connecting:
        return Text('$platformName: Connecting...',
            style: const TextStyle(color: Colors.orange));
      case CrossLiveStatus.connected:
        return Text('$platformName: Live ✅',
            style: const TextStyle(color: Colors.green));
      case CrossLiveStatus.failed:
        return Text('$platformName: Failed ❌',
            style: const TextStyle(color: Colors.red));
    }
  }
}
