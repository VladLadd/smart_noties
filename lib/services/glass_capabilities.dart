import 'dart:ui' as ui;
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import '../providers/appearance_provider.dart';

/// Поддержка фильтра не означает, что усиленный рендерер уже загружен.
class GlassCapabilities {
  static bool get supportsShaderFilters =>
      ui.ImageFilter.isShaderFilterSupported;

  static bool useBlur(BuildContext context) =>
      !MediaQuery.highContrastOf(context) &&
      context.watch<AppearanceProvider?>()?.mode != GlassMode.simple;
}
