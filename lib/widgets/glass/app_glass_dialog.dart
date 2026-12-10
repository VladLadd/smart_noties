import 'package:flutter/material.dart';
import 'app_glass_surface.dart';

class AppGlassDialog extends StatelessWidget {
  final Widget title;
  final Widget content;
  final List<Widget> actions;
  const AppGlassDialog(
      {super.key,
      required this.title,
      required this.content,
      this.actions = const []});
  @override
  Widget build(BuildContext context) => Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: AppGlassSurface(
              material: GlassMaterial.dialog,
              padding: const EdgeInsets.all(24),
              child: SingleChildScrollView(
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                    DefaultTextStyle(
                        style: Theme.of(context).textTheme.titleLarge!,
                        child: title),
                    const SizedBox(height: 16),
                    content,
                    if (actions.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      OverflowBar(
                          alignment: MainAxisAlignment.end, children: actions)
                    ],
                  ])))));
}
