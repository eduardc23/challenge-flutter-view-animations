import 'package:material_ui/material_ui.dart';

/// Modelo de estado global de la aplicación.
/// Contiene información sobre la orientación actual, el tamaño de la pantalla
/// y otros estados relevantes para la UI responsiva y animaciones.
class AppState with ChangeNotifier {
  Orientation _orientation = Orientation.portrait;
  Size _screenSize = Size.zero;
  bool _isAnimationActive = false;
  double _animationProgress = 0.0;

  /// Orientación actual de la pantalla (portrait/landscape).
  Orientation get orientation => _orientation;

  /// Tamaño actual de la pantalla.
  Size get screenSize => _screenSize;

  /// Indica si una animación está activa.
  bool get isAnimationActive => _isAnimationActive;

  /// Progreso de la animación actual (0.0 a 1.0).
  double get animationProgress => _animationProgress;

  /// Actualiza la orientación y notifica a los listeners.
  void updateOrientation(Orientation newOrientation) {
    if (_orientation != newOrientation) {
      _orientation = newOrientation;
      _isAnimationActive = true;
      notifyListeners();
    }
  }

  /// Actualiza el tamaño de la pantalla y notifica a los listeners.
  void updateScreenSize(Size newSize) {
    if (_screenSize != newSize) {
      _screenSize = newSize;
      notifyListeners();
    }
  }

  /// Actualiza el progreso de la animación y notifica a los listeners.
  void updateAnimationProgress(double progress) {
    _animationProgress = progress.clamp(0.0, 1.0);
    notifyListeners();
  }

  /// Finaliza la animación y notifica a los listeners.
  void finishAnimation() {
    _isAnimationActive = false;
    notifyListeners();
  }
}