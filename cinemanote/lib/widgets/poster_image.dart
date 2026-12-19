import 'package:cinemanote/theme/app_theme.dart';
import 'package:flutter/material.dart';

// Poster from assets/posters, or a "No artwork" box when there is none (S9).
class PosterImage extends StatelessWidget {
  final String? assetPath;
  final double width;
  final double height;
  final double borderRadius;

  const PosterImage({
    super.key,
    required this.assetPath,
    required this.width,
    required this.height,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    if (assetPath == null) return _placeholder();

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.asset(
        assetPath!,
        width: width,
        height: height,
        fit: BoxFit.cover,
        // file missing → show the placeholder instead of an error
        errorBuilder: (context, error, stackTrace) => _placeholder(),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: AppTheme.border),
      ),
      // FittedBox shrinks the content so it fits small thumbnails too
      child: const FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: EdgeInsets.all(AppTheme.spaceSm),
          child: Column(
            children: [
              Icon(Icons.movie_outlined, color: AppTheme.mutedText, size: 28),
              SizedBox(height: AppTheme.spaceXs),
              Text(
                'No artwork',
                style: TextStyle(color: AppTheme.mutedText, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
