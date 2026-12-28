import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'adaptive.dart';
import 'theme.dart';

/// Base sizes for [TrIcon.size], from largest to smallest.
///
/// These constants follow the same scaling rules as custom numeric sizes.
abstract final class TrIconSize {
  static const double h1 = 32;
  static const double h2 = 28;
  static const double h3 = 24;
  static const double h4 = 20;
  static const double h5 = 18;
  static const double h6 = 16;
}

/// A consistently sized icon that preserves the surrounding IconTheme color.
class TrIcon extends StatelessWidget {
  const TrIcon(
    this.icon, {
    super.key,
    this.size = TrIconSize.h5,
    this.adaptiveSize = true,
    this.fill,
    this.weight,
    this.grade,
    this.opticalSize,
    this.color,
    this.shadows,
    this.semanticLabel,
    this.textDirection,
    this.applyTextScaling,
    this.blendMode,
    this.fontWeight,
  });

  final IconData? icon;

  /// A [TrIconSize] preset or a custom logical size before adaptive scaling.
  /// Pass null to take the size from the surrounding [IconTheme].
  final double? size;
  final double? fill, weight, grade, opticalSize;

  /// Whether [size] follows the current responsive icon scale.
  ///
  /// Flutter dimensions are logical pixels. Set this to false when an icon
  /// needs a fixed logical-pixel size in every viewport.
  final bool adaptiveSize;
  final Color? color;
  final List<Shadow>? shadows;
  final String? semanticLabel;
  final TextDirection? textDirection;
  final bool? applyTextScaling;
  final BlendMode? blendMode;
  final FontWeight? fontWeight;

  @override
  Widget build(BuildContext context) {
    final baseSize = size ?? IconTheme.of(context).size ?? 24;
    return Icon(
      icon,
      size: adaptiveSize ? context.trAdaptive.iconSize(baseSize) : baseSize,
      fill: fill,
      weight: weight,
      grade: grade,
      opticalSize: opticalSize,
      color: color,
      shadows: shadows,
      semanticLabel: semanticLabel,
      textDirection: textDirection,
      applyTextScaling: applyTextScaling,
      blendMode: blendMode,
      fontWeight: fontWeight,
    );
  }
}

/// An image with consistent clipping, loading feedback and error presentation.
class TrImage extends StatelessWidget {
  const TrImage({
    super.key,
    required this.image,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
    this.color,
    this.colorBlendMode,
    this.opacity,
    this.repeat = ImageRepeat.noRepeat,
    this.centerSlice,
    this.matchTextDirection = false,
    this.semanticLabel,
    this.excludeFromSemantics = false,
    this.placeholder,
    this.errorBuilder,
    this.gaplessPlayback = true,
    this.isAntiAlias = false,
    this.filterQuality = FilterQuality.medium,
  });

  TrImage.asset(
    String name, {
    Key? key,
    double? width,
    double? height,
    BoxFit? fit = BoxFit.cover,
    AlignmentGeometry alignment = Alignment.center,
    BorderRadiusGeometry borderRadius = const BorderRadius.all(
      Radius.circular(12),
    ),
    Color? color,
    BlendMode? colorBlendMode,
    Animation<double>? opacity,
    ImageRepeat repeat = ImageRepeat.noRepeat,
    Rect? centerSlice,
    bool matchTextDirection = false,
    String? semanticLabel,
    bool excludeFromSemantics = false,
    Widget? placeholder,
    ImageErrorWidgetBuilder? errorBuilder,
    bool gaplessPlayback = true,
    bool isAntiAlias = false,
    FilterQuality filterQuality = FilterQuality.medium,
    String? package,
  }) : this(
         key: key,
         image: AssetImage(name, package: package),
         width: width,
         height: height,
         fit: fit,
         alignment: alignment,
         borderRadius: borderRadius,
         color: color,
         colorBlendMode: colorBlendMode,
         opacity: opacity,
         repeat: repeat,
         centerSlice: centerSlice,
         matchTextDirection: matchTextDirection,
         semanticLabel: semanticLabel,
         excludeFromSemantics: excludeFromSemantics,
         placeholder: placeholder,
         errorBuilder: errorBuilder,
         gaplessPlayback: gaplessPlayback,
         isAntiAlias: isAntiAlias,
         filterQuality: filterQuality,
       );

  TrImage.network(
    String url, {
    Key? key,
    double? width,
    double? height,
    BoxFit? fit = BoxFit.cover,
    AlignmentGeometry alignment = Alignment.center,
    BorderRadiusGeometry borderRadius = const BorderRadius.all(
      Radius.circular(12),
    ),
    Color? color,
    BlendMode? colorBlendMode,
    Animation<double>? opacity,
    ImageRepeat repeat = ImageRepeat.noRepeat,
    Rect? centerSlice,
    bool matchTextDirection = false,
    String? semanticLabel,
    bool excludeFromSemantics = false,
    Widget? placeholder,
    ImageErrorWidgetBuilder? errorBuilder,
    bool gaplessPlayback = true,
    bool isAntiAlias = false,
    FilterQuality filterQuality = FilterQuality.medium,
    Map<String, String>? headers,
  }) : this(
         key: key,
         image: NetworkImage(url, headers: headers),
         width: width,
         height: height,
         fit: fit,
         alignment: alignment,
         borderRadius: borderRadius,
         color: color,
         colorBlendMode: colorBlendMode,
         opacity: opacity,
         repeat: repeat,
         centerSlice: centerSlice,
         matchTextDirection: matchTextDirection,
         semanticLabel: semanticLabel,
         excludeFromSemantics: excludeFromSemantics,
         placeholder: placeholder,
         errorBuilder: errorBuilder,
         gaplessPlayback: gaplessPlayback,
         isAntiAlias: isAntiAlias,
         filterQuality: filterQuality,
       );

  TrImage.memory(
    Uint8List bytes, {
    Key? key,
    double? width,
    double? height,
    BoxFit? fit = BoxFit.cover,
    AlignmentGeometry alignment = Alignment.center,
    BorderRadiusGeometry borderRadius = const BorderRadius.all(
      Radius.circular(12),
    ),
    Color? color,
    BlendMode? colorBlendMode,
    Animation<double>? opacity,
    ImageRepeat repeat = ImageRepeat.noRepeat,
    Rect? centerSlice,
    bool matchTextDirection = false,
    String? semanticLabel,
    bool excludeFromSemantics = false,
    Widget? placeholder,
    ImageErrorWidgetBuilder? errorBuilder,
    bool gaplessPlayback = true,
    bool isAntiAlias = false,
    FilterQuality filterQuality = FilterQuality.medium,
  }) : this(
         key: key,
         image: MemoryImage(bytes),
         width: width,
         height: height,
         fit: fit,
         alignment: alignment,
         borderRadius: borderRadius,
         color: color,
         colorBlendMode: colorBlendMode,
         opacity: opacity,
         repeat: repeat,
         centerSlice: centerSlice,
         matchTextDirection: matchTextDirection,
         semanticLabel: semanticLabel,
         excludeFromSemantics: excludeFromSemantics,
         placeholder: placeholder,
         errorBuilder: errorBuilder,
         gaplessPlayback: gaplessPlayback,
         isAntiAlias: isAntiAlias,
         filterQuality: filterQuality,
       );

  final ImageProvider<Object> image;
  final double? width, height;
  final BoxFit? fit;
  final AlignmentGeometry alignment;
  final BorderRadiusGeometry borderRadius;
  final Color? color;
  final BlendMode? colorBlendMode;
  final Animation<double>? opacity;
  final ImageRepeat repeat;
  final Rect? centerSlice;
  final bool matchTextDirection;
  final String? semanticLabel;
  final bool excludeFromSemantics;
  final Widget? placeholder;
  final ImageErrorWidgetBuilder? errorBuilder;
  final bool gaplessPlayback;
  final bool isAntiAlias;
  final FilterQuality filterQuality;

  @override
  Widget build(BuildContext context) {
    final adaptive = context.trAdaptive;
    final image = Image(
      image: this.image,
      width: width == null ? null : adaptive.componentSize(width!),
      height: height == null ? null : adaptive.componentSize(height!),
      color: color,
      colorBlendMode: colorBlendMode,
      opacity: opacity,
      fit: fit,
      alignment: alignment,
      repeat: repeat,
      centerSlice: centerSlice,
      matchTextDirection: matchTextDirection,
      semanticLabel: semanticLabel,
      excludeFromSemantics: excludeFromSemantics,
      gaplessPlayback: gaplessPlayback,
      isAntiAlias: isAntiAlias,
      filterQuality: filterQuality,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || frame != null) {
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: KeyedSubtree(
              key: const ValueKey('tr-image-loaded'),
              child: child,
            ),
          );
        }
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: KeyedSubtree(
            key: const ValueKey('tr-image-loading'),
            child: placeholder ?? const _TrImagePlaceholder(loading: true),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) =>
          errorBuilder?.call(context, error, stackTrace) ??
          const _TrImagePlaceholder(),
    );
    return ClipRRect(
      borderRadius: borderRadius * adaptive.component,
      child: image,
    );
  }
}

class _TrImagePlaceholder extends StatelessWidget {
  const _TrImagePlaceholder({this.loading = false});

  final bool loading;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.ui.soft,
    child: Center(
      child: loading
          ? SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: context.ui.muted,
              ),
            )
          : TrIcon(LucideIcons.imageOff, size: 20, color: context.ui.muted),
    ),
  );
}
