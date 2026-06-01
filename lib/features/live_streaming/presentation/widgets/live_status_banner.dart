import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/host_notifier.dart';

class LiveStatusBanner extends ConsumerWidget {
  const LiveStatusBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hostState = ref.watch(hostStateProvider);

    if (!hostState.isLive) {
      return const SizedBox.shrink();
    }

    String text = '🔴 Live';
    Color color = Colors.red;
    VoidCallback? onTap;

    final platformName = hostState.platform == 'facebook' ? 'Facebook' : 'Restream';

    switch (hostState.crossLiveStatus) {
      case CrossLiveStatus.idle:
        text = '🔴 Live';
        color = Colors.red;
        break;
      case CrossLiveStatus.connecting:
        text = '🔄 Connecting to $platformName...';
        color = Colors.orange;
        break;
      case CrossLiveStatus.connected:
        text = '🔴 Live | $platformName ✅';
        color = Colors.green;
        break;
      case CrossLiveStatus.failed:
        text = '🔴 Live | $platformName ❌ - tap to retry';
        color = Colors.red;
        onTap = () {
          if (hostState.platform == 'facebook') {
            ref.read(hostStateProvider.notifier).startFacebookLive();
          } else if (hostState.platform == 'restream') {
            ref.read(hostStateProvider.notifier).startRestreamLive();
          }
        };
        break;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      width: double.infinity,
      height: hostState.isLive ? 40 : 0,
      color: color,
      child: hostState.isLive
          ? Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                child: Center(
                  child: SingleChildScrollView(
                    child: Text(
                      text,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            )
          : null,
    );
  }
}
