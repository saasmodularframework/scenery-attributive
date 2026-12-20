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
  GalleryFilter('photo-noir', 'Filter-05', MaterialCommunityIcons.theme_light_dark),
  GalleryFilter('photo-process', 'Filter-06', MaterialCommunityIcons.cached),
  GalleryFilter('photo-tonal', 'Filter-07', MaterialCommunityIcons.format_color_fill),
  GalleryFilter('photo-transfer', 'Filter-08', MaterialCommunityIcons.swap_horizontal),
  GalleryFilter('sepia', 'Filter-09', MaterialCommunityIcons.image_filter_vintage),
  GalleryFilter('invert', 'Filter-10', MaterialCommunityIcons.invert_colors),
  GalleryFilter('posterize', 'Filter-11', MaterialCommunityIcons.layers),
  GalleryFilter('vignette', 'Filter-12', MaterialCommunityIcons.image_filter_center_focus),
  GalleryFilter('bloom', 'Filter-13', MaterialCommunityIcons.flare),
  GalleryFilter('gloom', 'Filter-14', MaterialCommunityIcons.cloud),
  GalleryFilter('pixellate', 'Filter-15', MaterialCommunityIcons.grid),
  GalleryFilter('pointillize', 'Filter-16', MaterialCommunityIcons.dots_grid),
  GalleryFilter('crystallize', 'Filter-17', MaterialCommunityIcons.hexagon_outline),
  GalleryFilter('comic', 'Filter-18', MaterialCommunityIcons.palette),
  GalleryFilter('edges', 'Filter-19', MaterialCommunityIcons.vector_square),
  GalleryFilter('edge-work', 'Filter-20', MaterialCommunityIcons.vector_polyline),
  GalleryFilter('gaussian-blur', 'Filter-21', MaterialCommunityIcons.blur),
  GalleryFilter('box-blur', 'Filter-22', MaterialCommunityIcons.blur_linear),
  GalleryFilter('disc-blur', 'Filter-23', MaterialCommunityIcons.blur_radial),
  GalleryFilter('motion-blur', 'Filter-24', MaterialCommunityIcons.run_fast),
  GalleryFilter('zoom-blur', 'Filter-25', MaterialCommunityIcons.magnify_scan),
  GalleryFilter('thermal', 'Filter-26', MaterialCommunityIcons.fire),
  GalleryFilter('xray', 'Filter-27', MaterialCommunityIcons.radioactive),
  GalleryFilter('twirl', 'Filter-28', MaterialCommunityIcons.rotate_right),
  GalleryFilter('pinch', 'Filter-29', MaterialCommunityIcons.target),
  GalleryFilter('kaleidoscope', 'Filter-30', MaterialCommunityIcons.star),
];
