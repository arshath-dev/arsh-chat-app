import 'package:flutter/material.dart';

/// Stories are planned for the next round; these keep the tab and route alive.
class StoriesScreen extends StatelessWidget {
  const StoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stories')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.auto_awesome_outlined, size: 64),
            SizedBox(height: 12),
            Text('Stories are coming soon', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          ]),
        ),
      ),
    );
  }
}

class StoryDetailScreen extends StatelessWidget {
  final String storyId;
  const StoryDetailScreen({super.key, required this.storyId});

  @override
  Widget build(BuildContext context) => const StoriesScreen();
}
