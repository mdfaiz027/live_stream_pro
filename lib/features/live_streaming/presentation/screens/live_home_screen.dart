import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/routes/route_names.dart';

class LiveHomeScreen extends StatelessWidget {
  const LiveHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.homeTitle)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => context.pushNamed(RouteNames.host),
              child: const Text(AppStrings.goLiveHost),
            ),
            const SizedBox(height: 20,),
            ElevatedButton(
              onPressed: () {
                // TODO: Audience screen pe le jaao
              },
              child: const Text(AppStrings.joinLiveAudience),
            ),

          ],
        ),
      ),
    );
  }
}
