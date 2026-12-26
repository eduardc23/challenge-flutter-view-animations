import 'package:flutter/foundation.dart';
import 'logger_client.dart';

class PerformanceLogger {
  final LoggerClient _loggerClient;

  PerformanceLogger(this._loggerClient);

  void logRenderTime(String widgetName, Duration duration) {
    logInfo('Render de $widgetName: ${_formatMs(duration)}');
  }

  void logFrameDrop(Duration frameTime) {
    logWarning('Frame perdido: ${_formatMs(frameTime)}');
  }

  void logMemoryUsage(int usedBytes, int totalBytes) {
    logInfo('Memoria: ${_formatMb(usedBytes)} de ${_formatMb(totalBytes)}');
  }

  void logLayoutPass(String widgetName, int widgetCount) {
    logDebug('Layout de $widgetName: $widgetCount widgets');
  }

  void logPaintPass(String widgetName, int paintedWidgets) {
    logDebug('Pintado de $widgetName: $paintedWidgets widgets');
  }

  void logBuildPass(String widgetName, Duration buildTime) {
    logInfo('Build de $widgetName: ${_formatMs(buildTime)}');
  }

  void logPerformanceMetric(String metricName, double value, String unit) {
    logInfo('$metricName: ${value.toStringAsFixed(2)} $unit');
  }

  void logError(String widgetName, String errorMessage) {
    _safely(() => _loggerClient.error('Error en $widgetName: $errorMessage'));
  }

  void logInfo(String message) {
    _safely(() => _loggerClient.info(message));
  }

  void logDebug(String message) {
    _safely(() => _loggerClient.debug(message));
  }

  void logWarning(String message) {
    _safely(() => _loggerClient.warning(message));
  }

  void _safely(VoidCallback log) {
    try {
      log();
    } catch (error) {
      debugPrint('No se pudo registrar la métrica: $error');
    }
  }

  String _formatMs(Duration duration) =>
      '${(duration.inMicroseconds / 1000).toStringAsFixed(2)} ms';

  String _formatMb(int bytes) =>
      '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
}
