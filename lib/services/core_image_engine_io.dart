import 'dart:io' show Platform;
import 'dart:ui' as ui;

import 'package:flutter_core_image_filters/flutter_core_image_filters.dart';

bool get coreImageSupported => Platform.isIOS || Platform.isMacOS;

dynamic _create(String id) {
  switch (id) {
    case 'photo-chrome':
      return CIPhotoEffectChromeConfiguration();
    case 'photo-fade':
      return CIPhotoEffectFadeConfiguration();
    case 'photo-instant':
      return CIPhotoEffectInstantConfiguration();
    case 'photo-mono':
      return CIPhotoEffectMonoConfiguration();
    case 'photo-noir':
      return CIPhotoEffectNoirConfiguration();
    case 'photo-process':
      return CIPhotoEffectProcessConfiguration();
    case 'photo-tonal':
      return CIPhotoEffectTonalConfiguration();
    case 'photo-transfer':
      return CIPhotoEffectTransferConfiguration();
    case 'sepia':
      return CISepiaToneConfiguration();
    case 'invert':
      return CIColorInvertConfiguration();
    case 'posterize':
      return CIColorPosterizeConfiguration();
    case 'vignette':
      return CIVignetteConfiguration();
    case 'bloom':
      return CIBloomConfiguration();
    case 'gloom':
      return CIGloomConfiguration();
    case 'pixellate':
      return CIPixellateConfiguration();
    case 'pointillize':
      return CIPointillizeConfiguration();
    case 'crystallize':
      return CICrystallizeConfiguration();
    case 'comic':
      return CIComicEffectConfiguration();
    case 'edges':
      return CIEdgesConfiguration();
    case 'edge-work':
      return CIEdgeWorkConfiguration();
    case 'gaussian-blur':
      return CIGaussianBlurConfiguration();
    case 'box-blur':
      return CIBoxBlurConfiguration();
    case 'disc-blur':
      return CIDiscBlurConfiguration();
    case 'motion-blur':
      return CIMotionBlurConfiguration();
    case 'zoom-blur':
      return CIZoomBlurConfiguration();
    case 'thermal':
      return CIThermalConfiguration();
    case 'xray':
      return CIXRayConfiguration();
    case 'twirl':
      return CITwirlDistortionConfiguration();
    case 'pinch':
      return CIPinchDistortionConfiguration();
    case 'kaleidoscope':
      return CIKaleidoscopeConfiguration();
  }
  return null;
}

Future<ui.Image?> applyCoreImage(String filterId, String assetPath) async {
  if (!coreImageSupported) return null;
  final cfg = _create(filterId);
  if (cfg == null) return null;
  try {
    final out = await cfg.export(AssetInputSource(assetPath));
    return out as ui.Image;
  } finally {
    try {
      cfg.dispose();
    } catch (_) {}
  }
}
