import 'package:cinemanote/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Phase 0 stub — final polish lands in Track B.
class StarRatingInput extends StatelessWidget {
  final int? rating;
  final ValueChanged<int?>? onChanged;
  final bool showClear;
  final bool readOnly;
  final double size;

  const StarRatingInput({
    super.key,
    required this.rating,
    this.onChanged,
    this.showClear = false,
    this.readOnly = false,
    this.size = 28,
  });

  @override
  Widget build(BuildContext context) {
    final current = rating ?? 0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: readOnly ? null : () => onChanged?.call(i),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Icon(
                i <= current ? Icons.star_rounded : Icons.star_outline_rounded,
                size: size,
                color: i <= current ? AppTheme.primary : AppTheme.mutedText,
              ),
            ),
          ),
        if (showClear && rating != null)
          TextButton(
            onPressed: readOnly ? null : () => onChanged?.call(null),
            child: const Text('Clear'),
          ),
      ],
    );
  }
}
