import 'dart:ui' show clampDouble, lerpDouble;

import 'package:material_ui/material_ui.dart';
import 'package:rocquet/core/settings/app_settings.dart';

/// Theme and text-scale shortcuts for widgets.
extension ThemeExtension on BuildContext {
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colors => Theme.of(this).colorScheme;
}

/// Sizes layout values in step with the app text scale.
extension TextScaleLerp on BuildContext {
  /// Linearly interpolates [from] to [to] across the supported text-scale
  /// range.
  ///
  /// [from] is returned at [AppSettings.minTextScale] and [to] at
  /// [AppSettings.maxTextScale]. Values outside that range are clamped.
  /// Use this for layout-owned sizes, not font sizes: Flutter already scales
  /// text through `MediaQuery`.
  ///
  /// ```dart
  /// width: context.textScaleLerp(from: 56, to: 72),
  /// ```
  double textScaleLerp({required double from, required double to}) {
    final textScale = MediaQuery.textScalerOf(this).scale(1);
    final progress = clampDouble(
      (textScale - AppSettings.minTextScale) /
          (AppSettings.maxTextScale - AppSettings.minTextScale),
      0,
      1,
    );
    return lerpDouble(from, to, progress)!;
  }
}
