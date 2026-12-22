import 'package:flutter/widgets.dart';

/// Contrato abstracto para el cliente de logging.
/// Las implementaciones concretas deben proveer métodos para registrar
/// mensajes de diferentes niveles de severidad.
abstract class LoggerClient {
  /// Registra un mensaje de nivel DEBUG.
  void debug(String message, {Map<String, dynamic>? context});

  /// Registra un mensaje de nivel INFO.
  void info(String message, {Map<String, dynamic>? context});

  /// Registra un mensaje de nivel WARNING.
  void warning(String message, {Map<String, dynamic>? context});

  /// Registra un mensaje de nivel ERROR.
  void error(String message, {Map<String, dynamic>? context, Object? error, StackTrace? stackTrace});

  /// Registra un mensaje de nivel FATAL.
  void fatal(String message, {Map<String, dynamic>? context, Object? error, StackTrace? stackTrace});
}

/// Extensión para facilitar el logging de eventos de UI.
extension LoggerClientUIExtension on LoggerClient {
  /// Registra un cambio de orientación.
  void logOrientationChange(Orientation orientation) {
    info('Orientation changed to ${orientation.name}');
  }

  /// Registra un cambio en el tamaño de la pantalla.
  void logScreenSizeChange(Size size) {
    info('Screen size changed to ${size.width}x${size.height}');
  }

  /// Registra el inicio de una animación.
  void logAnimationStart(String animationName) {
    info('Animation started: $animationName');
  }

  /// Registra el fin de una animación.
  void logAnimationEnd(String animationName) {
    info('Animation completed: $animationName');
  }

  /// Registra un error en la UI.
  void logUIError(String message, {Object? error, StackTrace? stackTrace}) {
    this.error(message, error: error, stackTrace: stackTrace);
  }
}