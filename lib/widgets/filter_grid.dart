import 'package:flutter/material.dart';

import '../data/gallery_filters.dart';

class FilterGrid extends StatelessWidget {
  final GalleryFilter selected;
  final ValueChanged<GalleryFilter> onSelect;

  const FilterGrid({super.key, required this.selected, required this.onSelect});

  static const double _width = 82, _height = 72;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.start,
      children: [
        for (final f in [originalFilter, ...galleryFilters])
          _FilterChip(filter: f, on: f.id == selected.id, scheme: cs, onTap: () => onSelect(f)),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final GalleryFilter filter;
  final bool on;
  final ColorScheme scheme;
  final VoidCallback onTap;

  const _FilterChip({required this.filter, required this.on, required this.scheme, required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: on,
        label: filter.title,
        child: Material(
          color: on ? scheme.primary : Colors.black45,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Container(
              width: FilterGrid._width,
              height: FilterGrid._height,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: on ? Colors.white : Colors.white24, width: on ? 2 : 1),
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(filter.icon, size: 26, color: on ? scheme.onPrimary : Colors.white),
                const SizedBox(height: 6),
                Text(
                  filter.title,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, height: 1.1, fontWeight: FontWeight.w700, color: on ? scheme.onPrimary : Colors.white),
                ),
              ]),
            ),
          ),
        ),
      );
}
