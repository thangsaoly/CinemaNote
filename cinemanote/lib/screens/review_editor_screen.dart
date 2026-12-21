import 'package:cinemanote/model/media_title.dart';
import 'package:cinemanote/service/viewing_service.dart';
import 'package:cinemanote/theme/app_theme.dart';
import 'package:cinemanote/widgets/poster_image.dart';
import 'package:cinemanote/widgets/star_rating_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Rating and review editor (rules V11-V15).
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
  static const int _maxChars = 500;

  int? _rating;
  late final TextEditingController _reviewController;
  final List<TextEditingValue> _undoStack = [];
  final List<TextEditingValue> _redoStack = [];
  late TextEditingValue _lastValue;
  bool _isRestoring = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.viewingService.record(widget.title.id)?.opinion;
    _rating = existing?.rating;
    _reviewController = TextEditingController(text: existing?.review ?? '');
    _lastValue = _reviewController.value;
    _reviewController.addListener(_handleControllerChanged);
  }

  @override
  void dispose() {
    _reviewController.removeListener(_handleControllerChanged);
    _reviewController.dispose();
    super.dispose();
  }

  // Save one history entry per edit so Ctrl+Z removes one character at a time.
  void _handleControllerChanged() {
    if (_isRestoring) return;
    final next = _reviewController.value;
    if (next.text == _lastValue.text &&
        next.selection == _lastValue.selection) {
      return;
    }
    if (next.text != _lastValue.text) {
      _undoStack.add(_lastValue);
      if (_undoStack.length > 200) _undoStack.removeAt(0);
      _redoStack.clear();
    }
    _lastValue = next;
  }

  void _restoreValue(TextEditingValue value) {
    _isRestoring = true;
    _reviewController.value = value;
    _lastValue = value;
    setState(() {});
    _isRestoring = false;
  }

  void _undo() {
    if (_undoStack.isEmpty) return;
    final current = _lastValue;
    final previous = _undoStack.removeLast();
    _redoStack.add(current);
    _restoreValue(previous);
  }

  void _redo() {
    if (_redoStack.isEmpty) return;
    final current = _lastValue;
    final next = _redoStack.removeLast();
    _undoStack.add(current);
    _restoreValue(next);
  }

  // Same rule as ViewingService.saveOpinion: trim first, then check length.
  int get _charCount => _reviewController.text.trim().length;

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
    widget.viewingService.clearOpinion(widget.title.id); // V15
    setState(() {
      _rating = null;
      _reviewController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final charCount = _charCount;
    final isOverLimit = charCount > _maxChars;
    final title = widget.title;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leadingWidth: 110,
        leading: Center(
          child: TextButton(
            onPressed: () => Navigator.pop(context, false),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('Cancel'),
          ),
        ),
        centerTitle: true,
        title: const Text('Review'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppTheme.spaceSm),
            child: FilledButton(
              onPressed: isOverLimit ? null : _save,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                minimumSize: const Size(0, 36),
                visualDensity: VisualDensity.compact,
              ),
              child: const Text('Save'),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.spaceMd),
        children: [
          Row(
            children: [
              PosterImage(
                assetPath: title.posterAsset,
                width: 44,
                height: 66,
                borderRadius: AppTheme.radiusSm,
              ),
              const SizedBox(width: AppTheme.spaceSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${title.isMovie ? 'Movie' : 'TV'} · ${title.year}',
                      style: const TextStyle(
                        color: AppTheme.mutedText,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceLg),
          Row(
            children: [
              StarRatingInput(
                rating: _rating,
                size: 26,
                onChanged: (value) => setState(() => _rating = value),
              ),
              const Spacer(),
              if (_rating != null)
                OutlinedButton(
                  onPressed: () => setState(() => _rating = null),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    minimumSize: const Size(0, 36),
                    visualDensity: VisualDensity.compact,
                  ),
                  child: const Text('Clear'),
                ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceMd),
          CallbackShortcuts(
            bindings: <ShortcutActivator, VoidCallback>{
              const SingleActivator(LogicalKeyboardKey.keyZ, control: true):
                  _undo,
              const SingleActivator(LogicalKeyboardKey.keyZ, meta: true): _undo,
              const SingleActivator(
                LogicalKeyboardKey.keyZ,
                control: true,
                shift: true,
              ): _redo,
              const SingleActivator(
                LogicalKeyboardKey.keyZ,
                meta: true,
                shift: true,
              ): _redo,
              const SingleActivator(LogicalKeyboardKey.keyY, control: true):
                  _redo,
            },
            child: TextField(
              controller: _reviewController,
              onChanged: (_) => setState(() {}),
              minLines: 5,
              maxLines: 6,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: InputDecoration(
                hintText: 'Share your thoughts...',
                fillColor: isOverLimit
                    ? AppTheme.danger.withValues(alpha: 0.12)
                    : AppTheme.card,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  borderSide: BorderSide(
                    color: isOverLimit ? AppTheme.danger : AppTheme.border,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  borderSide: BorderSide(
                    color: isOverLimit ? AppTheme.danger : AppTheme.primary,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spaceXs),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              isOverLimit
                  ? '$charCount / $_maxChars — Max $_maxChars chars'
                  : '$charCount / $_maxChars characters',
              style: TextStyle(
                color: isOverLimit ? AppTheme.danger : AppTheme.mutedText,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spaceLg),
          Center(
            child: TextButton(
              onPressed: _clearOpinion,
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.danger,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: const Text(
                'Clear Rating & Review',
                style: TextStyle(fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
