import 'package:flutter/material.dart';

class LiveHomeScreen extends StatelessWidget {
  const LiveHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Live Streaming')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () {
                // TODO: Host screen pe le jaao
              },
              child: const Text('Go Live (Host)'),
            ),
            SizedBox(height: 20,),
            ElevatedButton(
              onPressed: () {
                // TODO: Audience screen pe le jaao
              },
              child: const Text('Join Live (Audience)'),
            ),

          ],
        ),
      ),
    );
  }
}
