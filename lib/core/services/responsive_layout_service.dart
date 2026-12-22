import 'dart:math' as math;

import 'package:flutter/widgets.dart';

class ScreenData {
  final Size size;
  final double devicePixelRatio;
  final Orientation orientation;

  ScreenData({
    required this.size,
    required this.devicePixelRatio,
    required this.orientation,
  });

  factory ScreenData.fromContext(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    return ScreenData(
      size: mediaQuery.size,
      devicePixelRatio: mediaQuery.devicePixelRatio,
      orientation: mediaQuery.orientation,
    );
  }

  bool get isPortrait => orientation == Orientation.portrait;
  bool get isLandscape => orientation == Orientation.landscape;
  bool get isHighDensity => devicePixelRatio >= 3.0;
  bool get isLowDensity => devicePixelRatio <= 1.0;
  /// Menos de 1 px lógico por lado (o un tamaño no finito) no permite
  /// calcular proporciones con sentido.
  bool get hasExtremeDimensions =>
      !size.isFinite || size.width < 1 || size.height < 1;
}

class ResponsiveLayoutService {
  static const double defaultAspectRatio = 1.0;
  static const double portraitAspectRatio = 0.5;
  static const double landscapeAspectRatio = 2.0;
  static const double highDensityScaleFactor = 0.8;
  static const double lowDensityScaleFactor = 1.2;

  double calculateAspectRatio(BuildContext context) {
    final data = ScreenData.fromContext(context);
    // Evita 0/0 (NaN) y la división por cero (Infinity).
    if (data.hasExtremeDimensions) return defaultAspectRatio;
    return (data.size.width / data.size.height)
        .clamp(portraitAspectRatio, landscapeAspectRatio);
  }

  Orientation getOrientation(BuildContext context) {
    return ScreenData.fromContext(context).orientation;
  }

  bool isPortraitMode(BuildContext context) {
    return ScreenData.fromContext(context).isPortrait;
  }

  bool isLandscapeMode(BuildContext context) {
    return ScreenData.fromContext(context).isLandscape;
  }

  double getScaledSize(
    BuildContext context,
    double baseWidth,
    double baseHeight,
  ) {
    final data = ScreenData.fromContext(context);
    if (data.hasExtremeDimensions || baseWidth <= 0 || baseHeight <= 0) {
      return 1.0;
    }
    final scale = math.min(
      data.size.width / baseWidth,
      data.size.height / baseHeight,
    );
    return scale;
  }

  Size getResponsiveContainerSize(
    BuildContext context, {
    double multiplier = 1.0,
  }) {
    final data = ScreenData.fromContext(context);
    if (data.hasExtremeDimensions) return Size.zero;
    final safeMultiplier =
        multiplier.isFinite ? multiplier.clamp(0.0, 1.0) : 1.0;
    return data.size * safeMultiplier;
  }
}