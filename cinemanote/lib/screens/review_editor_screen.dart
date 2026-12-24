import 'package:cinemanote/model/media_title.dart';
import 'package:cinemanote/service/viewing_service.dart';
import 'package:cinemanote/widgets/poster_image.dart';
import 'package:cinemanote/widgets/star_rating_input.dart';
import 'package:flutter/material.dart';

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
  static const _maxChars = 500;

  final _reviewController = TextEditingController();
  int? _rating;

  @override
  void initState() {
    super.initState();
    final opinion = widget.viewingService.record(widget.title.id)?.opinion;
    _rating = opinion?.rating;
    _reviewController.text = opinion?.review ?? '';
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  void _save() {
    final error = widget.viewingService.saveOpinion(
      widget.title.id,
      rating: _rating,
      review: _reviewController.text,
    );
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    Navigator.pop(context, true);
  }

  void _clearOpinion() {
    widget.viewingService.clearOpinion(widget.title.id);
    setState(() {
      _rating = null;
      _reviewController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.title;
    // saveOpinion trims the review, so count it the same way
    final count = _reviewController.text.trim().length;
    final tooLong = count > _maxChars;

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 90,
        leading: TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        centerTitle: true,
        title: const Text('Review'),
        actions: [
          FilledButton(
            onPressed: tooLong ? null : _save,
            child: const Text('Save'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: PosterImage(
              assetPath: title.posterAsset,
              width: 40,
              height: 60,
            ),
            title: Text(title.title),
            subtitle: Text('${title.isMovie ? 'Movie' : 'TV'} · ${title.year}'),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              StarRatingInput(
                rating: _rating,
                onChanged: (value) => setState(() => _rating = value),
              ),
              const Spacer(),
              if (_rating != null)
                OutlinedButton(
                  onPressed: () => setState(() => _rating = null),
                  child: const Text('Clear'),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _reviewController,
            onChanged: (_) => setState(() {}),
            minLines: 5,
            maxLines: 6,
            decoration: InputDecoration(
              hintText: 'Share your thoughts...',
              helperText: '$count / $_maxChars characters',
              errorText: tooLong
                  ? '$count / $_maxChars — Max $_maxChars chars'
                  : null,
            ),
          ),
          const SizedBox(height: 24),
          TextButton(
            onPressed: _clearOpinion,
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            child: const Text('Clear Rating & Review'),
          ),
        ],
      ),
    );
  }
}
