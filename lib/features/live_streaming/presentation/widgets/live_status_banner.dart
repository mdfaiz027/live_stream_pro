import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/host_notifier.dart';

class LiveStatusBanner extends ConsumerWidget {
  const LiveStatusBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hostState = ref.watch(hostStateProvider);

    if (!hostState.isLive) {
      return const SizedBox.shrink();
    }

    String text = AppStrings.broadcasting;
    Color color = Colors.white24;
    IconData icon = Icons.radio_button_checked_rounded;
    VoidCallback? onTap;

    final platformName = hostState.platform == 'facebook' ? 'Facebook' : 'Restream';

    switch (hostState.crossLiveStatus) {
      case CrossLiveStatus.idle:
        text = AppStrings.localBroadcastActive;
        color = Colors.white10;
        icon = Icons.sensors_rounded;
        break;
      case CrossLiveStatus.connecting:
        text = '${AppStrings.connectingTo}${platformName.toUpperCase()}...';
        color = Colors.orangeAccent.withOpacity(0.2);
        icon = Icons.sync_rounded;
        break;
      case CrossLiveStatus.connected:
        text = '${AppStrings.liveOn}${platformName.toUpperCase()}';
        color = AppColors.success.withOpacity(0.2);
        icon = Icons.check_circle_rounded;
        break;
      case CrossLiveStatus.failed:
        text = '${platformName.toUpperCase()}${AppStrings.connectionFailed}';
        color = AppColors.error.withOpacity(0.2);
        icon = Icons.error_outline_rounded;
        onTap = () {
          if (hostState.platform == 'facebook') {
            ref.read(hostStateProvider.notifier).startFacebookLive();
          } else if (hostState.platform == 'restream') {
            ref.read(hostStateProvider.notifier).startRestreamLive();
          }
        };
        break;
    }

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white70, size: 18),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  letterSpacing: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 8),
              const Icon(Icons.refresh_rounded, color: Colors.white54, size: 14),
            ]
          ],
        ),
      ),
    );
  }
}
