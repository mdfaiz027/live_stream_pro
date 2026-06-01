import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/routes/route_names.dart';
import '../../../../core/theme/app_colors.dart';

class LiveHomeScreen extends StatelessWidget {
  const LiveHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // 1. Solid Base Background
          Positioned.fill(
            child: Container(color: AppColors.background),
          ),

          // 2. Decorative Blurred Orbs (Positioned to fill the screen space)
          Positioned(
            top: -size.height * 0.1,
            right: -size.width * 0.2,
            child: _BlurredCircle(
              color: AppColors.primary.withOpacity(0.4),
              size: size.width * 0.8,
            ),
          ),
          Positioned(
            top: size.height * 0.3,
            left: -size.width * 0.3,
            child: _BlurredCircle(
              color: AppColors.accent.withOpacity(0.15),
              size: size.width * 0.6,
            ),
          ),
          Positioned(
            bottom: -size.height * 0.1,
            right: -size.width * 0.1,
            child: _BlurredCircle(
              color: AppColors.secondary.withOpacity(0.2),
              size: size.width * 0.7,
            ),
          ),

          // 3. Subtle Mesh Gradient Overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.topLeft,
                  radius: 1.5,
                  colors: [
                    Colors.white.withOpacity(0.03),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // 4. Main Content
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 60),
                          const Text(
                            AppStrings.futureOfStreaming,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.8,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            AppStrings.liveStreamingCaps,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 48,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -2.0,
                              height: 1.0,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            height: 4,
                            width: 60,
                            decoration: BoxDecoration(
                              gradient: AppColors.premiumGradient,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          
                          // Use a Spacer-like behavior in a ScrollView via a flexible area
                          SizedBox(height: size.height * 0.15),

                          _PremiumMenuCard(
                            title: AppStrings.goLiveHost.toUpperCase(),
                            subtitle: AppStrings.hostSubtitle,
                            icon: Icons.sensors_rounded,
                            gradient: AppColors.premiumGradient,
                            onTap: () => context.pushNamed(RouteNames.host),
                          ),
                          const SizedBox(height: 24),
                          _PremiumMenuCard(
                            title: AppStrings.watchNow,
                            subtitle: AppStrings.audienceSubtitle,
                            icon: Icons.explore_rounded,
                            isGlass: true,
                            onTap: () => context.pushNamed(RouteNames.audience),
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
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
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
        child: Container(color: Colors.transparent),
      ),
    );
  }
}

class _PremiumMenuCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Gradient? gradient;
  final bool isGlass;
  final VoidCallback onTap;

  const _PremiumMenuCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.gradient,
    this.isGlass = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: isGlass ? 15 : 0, sigmaY: isGlass ? 15 : 0),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(28),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: gradient,
              color: isGlass ? Colors.white.withOpacity(0.03) : null,
              border: Border.all(
                color: isGlass ? Colors.white.withOpacity(0.08) : Colors.white.withOpacity(0.1),
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(icon, color: Colors.white, size: 32),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Colors.white.withOpacity(0.3),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
