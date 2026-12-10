import 'package:flutter/material.dart';
import 'app_glass_surface.dart';

class AppGlassSegmentedControl<T> extends StatefulWidget {
  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;
  final bool surface;
  const AppGlassSegmentedControl(
      {super.key,
      required this.options,
      required this.value,
      required this.onChanged,
      this.surface = true});
  @override
  State<AppGlassSegmentedControl<T>> createState() => _SegmentsState<T>();
}

class _SegmentsState<T> extends State<AppGlassSegmentedControl<T>>
    with TickerProviderStateMixin {
  TabController? _controller;
  bool? _reduced;
  int get _index => widget.options.keys.toList().indexOf(widget.value);
  void _configure() {
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (_controller?.length == widget.options.length && reduced == _reduced) {
      return;
    }
    _controller?.dispose();
    _reduced = reduced;
    _controller = TabController(
        length: widget.options.length,
        initialIndex: _index,
        vsync: this,
        animationDuration: Duration(milliseconds: reduced ? 0 : 260));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _configure();
  }

  @override
  void didUpdateWidget(covariant AppGlassSegmentedControl<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _configure();
    if (_controller!.index != _index) _controller!.animateTo(_index);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const tabRadius = BorderRadius.all(Radius.circular(24));
    final content = TabBar(
      controller: _controller,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      dividerColor: Colors.transparent,
      indicatorSize: TabBarIndicatorSize.tab,
      splashBorderRadius: tabRadius,
      labelColor: scheme.onSecondaryContainer,
      unselectedLabelColor: scheme.onSurfaceVariant,
      labelPadding: const EdgeInsets.symmetric(horizontal: 16),
      indicator: BoxDecoration(
          borderRadius: tabRadius,
          color: scheme.secondaryContainer,
          border: Border.all(color: scheme.secondary.withValues(alpha: .32))),
      onTap: (index) => widget.onChanged(widget.options.keys.elementAt(index)),
      tabs: [
        for (final label in widget.options.values) Tab(child: Text(label))
      ],
    );
    return widget.surface
        ? AppGlassSurface(padding: const EdgeInsets.all(4), child: content)
        : content;
  }
}
