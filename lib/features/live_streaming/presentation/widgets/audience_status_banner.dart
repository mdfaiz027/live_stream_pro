import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/audience_notifier.dart';

class AudienceStatusBanner extends ConsumerWidget {
  const AudienceStatusBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audState = ref.watch(audienceProvider);

    if (!audState.isJoined) {
      return const SizedBox.shrink();
    }

    final isWatching = audState.remoteUid != null;
    final text = isWatching ? '👀 Watching LIVE' : '⌛ Waiting for host...';
    final color = isWatching ? Colors.green : Colors.orange;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      width: double.infinity,
      height: audState.isJoined ? 40 : 0,
      color: color,
      child: audState.isJoined
          ? Center(
              child: Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : null,
    );
  }
}
