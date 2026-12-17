import 'package:cinemanote/model/media_title.dart';
import 'package:cinemanote/service/viewing_service.dart';
import 'package:cinemanote/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Phase 0 stub — full Review Editor screen lands in Track B.
class ReviewEditorScreen extends StatefulWidget {
  final MediaTitle title;
  final ViewingService viewingService;

  const ReviewEditorScreen({
    super.key,
    required this.title,
    required this.viewingService,
  });

  @override
  State<ReviewEditorScreen> createState() => _ReviewEditorScreenState();
}

class _ReviewEditorScreenState extends State<ReviewEditorScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Review')),
      body: const Center(
        child: Text(
          'Review editor coming soon.',
          style: TextStyle(color: AppTheme.mutedText),
        ),
      ),
    );
  }
}
