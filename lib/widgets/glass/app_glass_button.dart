import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

/// Material сохраняет клавиатуру, фокус, semantics и disabled-состояние.
class AppGlassButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final String? tooltip;
  final bool prominent;
  const AppGlassButton(
      {super.key,
      required this.child,
      this.onPressed,
      this.tooltip,
      this.prominent = false});
  @override
  State<AppGlassButton> createState() => _AppGlassButtonState();
}

class _AppGlassButtonState extends State<AppGlassButton>
    with SingleTickerProviderStateMixin {
  late final _scale = AnimationController.unbounded(vsync: this, value: 1);

  void _animate(bool pressed) {
    if (widget.onPressed == null || MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    _scale.animateWith(SpringSimulation(
        const SpringDescription(mass: 1, stiffness: 500, damping: 32),
        _scale.value,
        pressed ? .95 : 1,
        _scale.velocity));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _scale.stop();
      _scale.value = 1;
    }
  }

  @override
  void dispose() {
    _scale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget button = Listener(
      onPointerDown: (_) => _animate(true),
      onPointerUp: (_) => _animate(false),
      onPointerCancel: (_) => _animate(false),
      child: ScaleTransition(
          scale: _scale,
          child: TextButton(
              onPressed: widget.onPressed,
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                foregroundColor:
                    widget.prominent ? scheme.onPrimary : scheme.onSurface,
                backgroundColor:
                    widget.prominent ? scheme.primary : Colors.transparent,
                shape: const StadiumBorder(),
              ),
              child: widget.child)),
    );
    if (widget.tooltip != null) {
      button = Tooltip(message: widget.tooltip!, child: button);
    }
    return button;
  }
}
