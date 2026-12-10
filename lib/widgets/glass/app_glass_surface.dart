import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../../services/glass_capabilities.dart';
import '../../theme/glass_theme.dart';

enum GlassMaterial { control, toolbar, dialog }

class AppGlassSurface extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final GlassMaterial material;
  final double? radius;
  const AppGlassSurface(
      {super.key,
      required this.child,
      this.padding = EdgeInsets.zero,
      this.material = GlassMaterial.control,
      this.radius});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final glass = Theme.of(context).extension<GlassTheme>() ??
        GlassTheme.fromScheme(scheme);
    final blurred = GlassCapabilities.useBlur(context);
    final shape = BorderRadius.circular(radius ?? glass.radius);
    final tint = material == GlassMaterial.dialog
        ? glass.tint.withValues(alpha: .96)
        : glass.tint;
    Widget content = DecoratedBox(
      decoration: BoxDecoration(
        color: blurred ? tint : scheme.surfaceContainerHigh,
        borderRadius: shape,
        border: Border.all(color: blurred ? glass.border : scheme.outline),
        gradient: blurred
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color.alphaBlend(glass.highlight, tint), tint])
            : null,
      ),
      child: Material(
          type: MaterialType.transparency,
          child: Padding(padding: padding, child: child)),
    );
    if (blurred) {
      content = BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: glass.blur, sigmaY: glass.blur),
        child: content,
      );
    }
    return ClipRRect(borderRadius: shape, child: content);
  }
}

/// Статичный фон: стекло заметно и в пустом списке, без фонового ticker.
class AppGlassBackdrop extends StatelessWidget {
  const AppGlassBackdrop({super.key});
  @override
  Widget build(BuildContext context) {
    if (!GlassCapabilities.useBlur(context)) return const SizedBox.expand();
    final scheme = Theme.of(context).colorScheme;
    return IgnorePointer(
        child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                  center: const Alignment(.9, -.8),
                  radius: 1.3,
                  colors: [
                    scheme.secondary.withValues(alpha: .10),
                    Theme.of(context).scaffoldBackgroundColor
                  ]),
            ),
            child: DecoratedBox(
                decoration: BoxDecoration(
              gradient: RadialGradient(
                  center: const Alignment(-.9, .8),
                  radius: 1,
                  colors: [
                    scheme.primary.withValues(alpha: .08),
                    Colors.transparent
                  ]),
            ))));
  }
}
