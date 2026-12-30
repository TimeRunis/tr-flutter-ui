import 'package:flutter/foundation.dart';

/// Optical settings for the floating navigation bar. The defaults reproduce
/// the original glass effect. Optical distances are in logical pixels.
@immutable
class TrLiquidGlassStyle {
  const TrLiquidGlassStyle({
    this.refractiveIndex = 1.5,
    this.centerZoom = .105,
    this.edgeWidth = 22,
    this.edgeDisplacement = 12,
    this.dispersion = 3.2,
    this.blurSigma = 20,
    this.tintOpacity = 1,
    this.lensExpansion = 1,
  }) : assert(refractiveIndex >= 1 && refractiveIndex < double.infinity),
       assert(centerZoom >= 0 && centerZoom <= 1),
       assert(edgeWidth >= 0 && edgeWidth < double.infinity),
       assert(edgeDisplacement >= 0 && edgeDisplacement < double.infinity),
       assert(dispersion >= 0 && dispersion < double.infinity),
       assert(blurSigma >= 0 && blurSigma < double.infinity),
       assert(tintOpacity >= 0 && tintOpacity <= 1),
       assert(lensExpansion >= 0 && lensExpansion < double.infinity);

  /// Relative index used by the simulated lens. At 1 the tab texture is
  /// unchanged, including dispersion. The frosted surface stays visible.
  final double refractiveIndex;

  /// Fraction of the distance toward the lens center sampled at index 1.5.
  final double centerZoom;

  /// Width of the curved edge. Zero disables edge distortion and dispersion.
  final double edgeWidth;

  /// Peak displacement at the edge at index 1.5.
  final double edgeDisplacement;

  /// Red and blue channel offset at the edge at index 1.5.
  final double dispersion;

  /// Background Gaussian blur. Zero skips the backdrop filter.
  final double blurSigma;

  /// Multiplier for the theme's frosted surface opacity, from 0 to 1.
  final double tintOpacity;

  /// Multiplier for the moving lens's growth and stretch. Zero keeps the
  /// selected tab's original dimensions without changing its hit area.
  final double lensExpansion;

  TrLiquidGlassStyle copyWith({
    double? refractiveIndex,
    double? centerZoom,
    double? edgeWidth,
    double? edgeDisplacement,
    double? dispersion,
    double? blurSigma,
    double? tintOpacity,
    double? lensExpansion,
  }) => TrLiquidGlassStyle(
    refractiveIndex: refractiveIndex ?? this.refractiveIndex,
    centerZoom: centerZoom ?? this.centerZoom,
    edgeWidth: edgeWidth ?? this.edgeWidth,
    edgeDisplacement: edgeDisplacement ?? this.edgeDisplacement,
    dispersion: dispersion ?? this.dispersion,
    blurSigma: blurSigma ?? this.blurSigma,
    tintOpacity: tintOpacity ?? this.tintOpacity,
    lensExpansion: lensExpansion ?? this.lensExpansion,
  );
}
