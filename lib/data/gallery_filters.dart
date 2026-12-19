import 'package:flutter/material.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';

class GalleryFilter {
  final String id, title;
  final IconData icon;
  const GalleryFilter(this.id, this.title, this.icon);
}

const GalleryFilter originalFilter = GalleryFilter('original', 'Original', MaterialCommunityIcons.image_outline);

const List<GalleryFilter> galleryFilters = [
  GalleryFilter('photo-chrome', 'Filter-01', MaterialCommunityIcons.camera_iris),
  GalleryFilter('photo-fade', 'Filter-02', MaterialCommunityIcons.circle_half_full),
  GalleryFilter('photo-instant', 'Filter-03', MaterialCommunityIcons.camera_timer),
  GalleryFilter('photo-mono', 'Filter-04', MaterialCommunityIcons.image_filter_black_white),
  GalleryFilter('photo-process', 'Filter-05', MaterialCommunityIcons.cached),
  GalleryFilter('photo-tonal', 'Filter-06', MaterialCommunityIcons.format_color_fill),
  GalleryFilter('photo-transfer', 'Filter-07', MaterialCommunityIcons.swap_horizontal),
  GalleryFilter('sepia', 'Filter-08', MaterialCommunityIcons.image_filter_vintage),
  GalleryFilter('invert', 'Filter-09', MaterialCommunityIcons.invert_colors),
  GalleryFilter('posterize', 'Filter-10', MaterialCommunityIcons.layers),
  GalleryFilter('vignette', 'Filter-11', MaterialCommunityIcons.image_filter_center_focus),
  GalleryFilter('gloom', 'Filter-12', MaterialCommunityIcons.cloud),
  GalleryFilter('pixellate', 'Filter-13', MaterialCommunityIcons.grid),
  GalleryFilter('pointillize', 'Filter-14', MaterialCommunityIcons.dots_grid),
];
