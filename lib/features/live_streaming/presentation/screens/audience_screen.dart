import 'dart:ui';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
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
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Video / Background Layer
          Positioned.fill(child: _buildMainContent(audState)),

          // Ambient Shadow Layer
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black.withOpacity(0.6), Colors.transparent, Colors.black.withOpacity(0.8)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),

          // Interactive UI inside SafeArea
          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      _CircleIconButton(
                        icon: Icons.close_rounded,
                        onTap: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          audState.isJoined ? '${AppStrings.roomLabel}${audState.channelName}' : AppStrings.joinStream,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 20,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ),
                      if (audState.remoteUid != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white24),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.remove_red_eye_rounded, color: AppColors.secondary, size: 14),
                              SizedBox(width: 6),
                              Text(AppStrings.watching, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1, color: Colors.white)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),

                // Audience Status Banner (Top Position within Safe Area)
                if (audState.isJoined)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: AudienceStatusBanner(),
                  ),

                const Spacer(),

                // Bottom Controls (part of Column within SafeArea)
                _buildBottomControls(audState),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(audState) {
    if (audState.isJoined) {
      if (audState.remoteUid != null) {
        return AgoraVideoView(
          controller: VideoViewController.remote(
            rtcEngine: ref.read(audienceProvider.notifier).repository.engine!,
            canvas: VideoCanvas(uid: audState.remoteUid),
            connection: RtcConnection(channelId: audState.channelName),
          ),
        );
      } else {
        return const Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: AppColors.secondary),
                SizedBox(height: 24),
                Text(
                  AppStrings.waitingForHost,
                  style: TextStyle(color: Colors.white70, letterSpacing: 2, fontWeight: FontWeight.w900, fontSize: 12),
                ),
              ],
            ),
          ),
        );
      }
    }

    return Center(
      child: SingleChildScrollView(
        child: audState.isLoading
            ? const CircularProgressIndicator(color: AppColors.secondary)
            : Icon(Icons.blur_on_rounded, size: 120, color: Colors.white.withOpacity(0.05)),
      ),
    );
  }

  Widget _buildBottomControls(audState) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.4),
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40)),
            border: Border.all(color: Colors.white10, width: 1),
          ),
          child: SingleChildScrollView(
            child: !audState.isJoined ? _buildJoinUI(audState) : _buildWatchingUI(audState),
          ),
        ),
      ),
    );
  }

  Widget _buildJoinUI(audState) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          AppStrings.enterRoomName,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 15,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _channelController,
          decoration: InputDecoration(
            hintText: AppStrings.enterChannelHint,
            prefixIcon: const Icon(Icons.search_rounded, color: AppColors.secondary),
            fillColor: Colors.white.withOpacity(0.05),
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () {
            final ch = _channelController.text.trim();
            if (ch.isNotEmpty) {
              ref.read(audienceProvider.notifier).joinChannel(ch);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.secondary,
            foregroundColor: Colors.black,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          child: const Text(AppStrings.joinStream),
        ),
      ],
    );
  }

  Widget _buildWatchingUI(audState) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white10),
            ),
            child: Row(
              children: [
                const Icon(Icons.chat_bubble_outline_rounded, color: Colors.white70, size: 20),
                const SizedBox(width: 12),
                Text(AppStrings.saySomething, style: TextStyle(color: Colors.white.withOpacity(0.3))),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        _CircleIconButton(
          icon: Icons.logout_rounded,
          onTap: () => ref.read(audienceProvider.notifier).leaveChannel(),
        ),
      ],
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.1), border: Border.all(color: Colors.white10)),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}
