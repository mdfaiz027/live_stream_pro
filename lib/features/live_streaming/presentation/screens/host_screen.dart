import 'dart:ui';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/host_notifier.dart';
import '../widgets/live_status_banner.dart';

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
    final Size size = MediaQuery.of(context).size;

    // Listen for state changes to show notifications
    ref.listen(hostStateProvider.select((s) => s.isLive), (previous, next) {
      if (previous == false && next == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppStrings.liveStartedSuccess, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else if (previous == true && next == false) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppStrings.liveEnded, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            backgroundColor: AppColors.accent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });

    ref.listen(hostStateProvider.select((s) => s.crossLiveStatus), (previous, next) {
      if (next == CrossLiveStatus.connected) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppStrings.connectedTo}${hostState.platform?.toUpperCase()}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Background Decorative Layer (Only when not live)
          if (!hostState.isLive) ...[
            Positioned.fill(child: Container(color: AppColors.background)),
            Positioned(
              top: -size.height * 0.1,
              left: -size.width * 0.2,
              child: _BlurredCircle(
                color: AppColors.primary.withOpacity(0.2),
                size: size.width * 0.8,
              ),
            ),
            Positioned(
              bottom: size.height * 0.2,
              right: -size.width * 0.3,
              child: _BlurredCircle(
                color: AppColors.accent.withOpacity(0.1),
                size: size.width * 0.7,
              ),
            ),
          ],

          // 2. Main Content Layer (Video or Setup Placeholder)
          Positioned.fill(child: _buildMainContent(hostState)),

          // 3. Ambient Overlays
          if (hostState.isLive)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.black54, Colors.transparent, Colors.black87],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),
            ),

          // 4. Interactive UI
          SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Column(
                    children: [
                      // Header
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        child: Row(
                          children: [
                            _CircleIconButton(
                              icon: Icons.arrow_back_ios_new_rounded,
                              onTap: () => Navigator.pop(context),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    hostState.isLive ? AppStrings.liveCaps : AppStrings.setupStream.toUpperCase(),
                                    style: TextStyle(
                                      color: hostState.isLive ? AppColors.secondary : AppColors.textSecondary,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 2.5,
                                      shadows: [
                                        Shadow(color: Colors.black.withOpacity(0.5), blurRadius: 4, offset: const Offset(0, 2))
                                      ],
                                    ),
                                  ),
                                  Text(
                                    hostState.isLive ? '${AppStrings.channelLabel}${hostState.channelName}' : AppStrings.goLiveHost,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 20,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (hostState.isLive)
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.accent.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AppColors.accent.withOpacity(0.5)),
                                ),
                                child: const Icon(Icons.videocam_rounded, color: AppColors.accent, size: 20),
                              ),
                          ],
                        ),
                      ),

                      // Status Banner
                      if (hostState.isLive)
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          child: LiveStatusBanner(),
                        ),

                      const Spacer(),

                      // Bottom Controls
                      _buildControls(hostState),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Error Message Overlay
          if (hostState.errorMessage != null)
            Positioned(
              bottom: 140,
              left: 24,
              right: 24,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      hostState.errorMessage!,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMainContent(HostState hostState) {
    if (hostState.isLive) {
      return AgoraVideoView(
        controller: VideoViewController(
          rtcEngine: ref.read(agoraRepositoryProvider).engine,
          canvas: const VideoCanvas(uid: 0),
        ),
      );
    }

    return Center(
      child: SingleChildScrollView(
        child: hostState.isLoading
            ? const CircularProgressIndicator(color: AppColors.primary)
            : Opacity(
                opacity: 0.1,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.sensors_rounded, size: 160, color: Colors.white),
                    const SizedBox(height: 20),
                    Text(
                      AppStrings.readyToBroadcast.toUpperCase(),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        letterSpacing: 4,
                        fontWeight: FontWeight.w900,
                        shadows: [
                          Shadow(color: Colors.black.withOpacity(0.3), blurRadius: 10)
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildControls(HostState hostState) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.03),
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40)),
            border: Border.all(color: Colors.white.withOpacity(0.1), width: 1.5),
          ),
          child: SingleChildScrollView(
            child: !hostState.isLive ? _buildSetupUI(hostState) : _buildLiveUI(hostState),
          ),
        ),
      ),
    );
  }

  Widget _buildSetupUI(HostState hostState) {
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
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            hintText: AppStrings.channelNameHint,
            prefixIcon: const Icon(Icons.tag_rounded, color: AppColors.primary),
            fillColor: Colors.white.withOpacity(0.05),
          ),
        ),
        const SizedBox(height: 32),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: hostState.isLoading
                ? null
                : () {
                    final channel = _channelController.text.trim();
                    if (channel.isNotEmpty) {
                      ref.read(hostStateProvider.notifier).startStream(channel);
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              padding: const EdgeInsets.symmetric(vertical: 20),
            ),
            child: hostState.isLoading
                ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white))
                : const Text(
                    AppStrings.startBroadcast,
                    style: TextStyle(letterSpacing: 1.5, fontWeight: FontWeight.w900),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildLiveUI(HostState hostState) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white10, width: 1.5),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedPlatform,
                    hint: const Text(AppStrings.externalPlatform, style: TextStyle(color: Colors.white38, fontSize: 14, fontWeight: FontWeight.w600)),
                    isExpanded: true,
                    dropdownColor: AppColors.surface,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                    items: const [
                      DropdownMenuItem(value: 'facebook', child: Text('Facebook Live')),
                      DropdownMenuItem(value: 'restream', child: Text('Restream.io')),
                    ],
                    onChanged: (v) => setState(() => _selectedPlatform = v),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            _buildCrossLiveAction(hostState),
          ],
        ),
        const SizedBox(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _ActionChip(
              icon: Icons.mic_rounded,
              label: AppStrings.mute,
              onTap: () {},
            ),
            _ActionChip(
              icon: Icons.switch_camera_rounded,
              label: AppStrings.flip,
              onTap: () {},
            ),
            _ActionChip(
              icon: Icons.stop_circle_rounded,
              label: AppStrings.end,
              color: AppColors.error,
              onTap: () => ref.read(hostStateProvider.notifier).endStream(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCrossLiveAction(HostState hostState) {
    final isConnected = hostState.crossLiveStatus == CrossLiveStatus.connected;
    final isConnecting = hostState.crossLiveStatus == CrossLiveStatus.connecting;

    return GestureDetector(
      onTap: isConnecting ? null : () {
        if (isConnected) {
          ref.read(hostStateProvider.notifier).stopCrossLive();
        } else if (_selectedPlatform != null) {
          _selectedPlatform == 'facebook'
              ? ref.read(hostStateProvider.notifier).startFacebookLive()
              : ref.read(hostStateProvider.notifier).startRestreamLive();
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
        decoration: BoxDecoration(
          color: isConnected ? AppColors.success.withOpacity(0.15) : AppColors.primary,
          borderRadius: BorderRadius.circular(20),
          border: isConnected ? Border.all(color: AppColors.success.withOpacity(0.5), width: 2) : null,
          boxShadow: isConnected ? [] : [
            BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))
          ],
        ),
        child: isConnecting
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white))
            : Text(
                isConnected ? AppStrings.pushing : AppStrings.pushLive,
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: Colors.white, letterSpacing: 1),
              ),
      ),
    );
  }
}

class _BlurredCircle extends StatelessWidget {
  final Color color;
  final double size;

  const _BlurredCircle({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
        child: Container(color: Colors.transparent),
      ),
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
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.08),
          border: Border.all(color: Colors.white.withOpacity(0.15), width: 1),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;

  const _ActionChip({required this.icon, required this.label, this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color?.withOpacity(0.15) ?? Colors.white.withOpacity(0.08),
              border: Border.all(color: color?.withOpacity(0.4) ?? Colors.white.withOpacity(0.15), width: 1.5),
            ),
            child: Icon(icon, color: color ?? Colors.white, size: 28),
          ),
          const SizedBox(height: 10),
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: color ?? Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.8,
            ),
          ),
        ],
      ),
    );
  }
}
