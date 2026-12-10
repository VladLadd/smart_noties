import 'package:flutter/material.dart';

@immutable
class GlassTheme extends ThemeExtension<GlassTheme> {
  final Color tint;
  final Color highlight;
  final Color border;
  final double blur;
  final double radius;

  const GlassTheme(
      {required this.tint,
      required this.highlight,
      required this.border,
      this.blur = 14,
      this.radius = 28});

  factory GlassTheme.fromScheme(ColorScheme scheme) {
    final dark = scheme.brightness == Brightness.dark;
    return GlassTheme(
      tint: scheme.surfaceContainerHigh.withValues(alpha: dark ? .86 : .90),
      highlight: scheme.primary.withValues(alpha: dark ? .16 : .06),
      border: scheme.onSurface.withValues(alpha: dark ? .18 : .12),
    );
  }

  @override
  GlassTheme copyWith(
          {Color? tint,
          Color? highlight,
          Color? border,
          double? blur,
          double? radius}) =>
      GlassTheme(
          tint: tint ?? this.tint,
          highlight: highlight ?? this.highlight,
          border: border ?? this.border,
          blur: blur ?? this.blur,
          radius: radius ?? this.radius);

  @override
  GlassTheme lerp(covariant GlassTheme? other, double t) {
    if (other == null) return this;
    return GlassTheme(
        tint: Color.lerp(tint, other.tint, t)!,
        highlight: Color.lerp(highlight, other.highlight, t)!,
        border: Color.lerp(border, other.border, t)!,
        blur: blur + (other.blur - blur) * t,
        radius: radius + (other.radius - radius) * t);
  }
}
