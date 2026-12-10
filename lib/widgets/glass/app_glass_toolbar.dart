import 'package:flutter/material.dart';
import 'app_glass_surface.dart';

class AppGlassToolbar extends StatelessWidget {
  final List<Widget> children;
  const AppGlassToolbar({super.key, required this.children});
  @override
  Widget build(BuildContext context) => AppGlassSurface(
      material: GlassMaterial.toolbar,
      padding: const EdgeInsets.all(6),
      child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: children));
}

class AppGlassSheet extends StatelessWidget {
  final Widget child;
  const AppGlassSheet({super.key, required this.child});
  @override
  Widget build(BuildContext context) => SafeArea(
      child: Padding(
          padding: const EdgeInsets.all(12),
          child: AppGlassSurface(
              material: GlassMaterial.dialog,
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: SingleChildScrollView(child: child))));
}
