import 'package:cinemanote/model/media_type.dart';
import 'package:cinemanote/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Phase 0 stub — final polish lands in Track A.
class MediaTypeFilterBar extends StatelessWidget {
  final MediaType? selectedType;
  final ValueChanged<MediaType?> onChanged;

  const MediaTypeFilterBar({
    super.key,
    required this.selectedType,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppTheme.spaceSm,
      children: [
        _buildChip(label: 'All', type: null),
        _buildChip(label: 'Movies', type: MediaType.movie),
        _buildChip(label: 'TV', type: MediaType.tv),
      ],
    );
  }

  Widget _buildChip({required String label, required MediaType? type}) {
    return ChoiceChip(
      label: Text(label),
      selected: selectedType == type,
      onSelected: (_) => onChanged(type),
    );
  }
}
