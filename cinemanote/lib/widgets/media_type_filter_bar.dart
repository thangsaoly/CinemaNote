import 'package:cinemanote/model/media_type.dart';
import 'package:flutter/material.dart';

// All / Movies / TV chips. "All" is null.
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
      spacing: 8,
      children: [
        _chip('All', null),
        _chip('Movies', MediaType.movie),
        _chip('TV', MediaType.tv),
      ],
    );
  }

  Widget _chip(String label, MediaType? type) {
    return ChoiceChip(
      label: Text(label),
      selected: selectedType == type,
      onSelected: (_) => onChanged(type),
    );
  }
}
