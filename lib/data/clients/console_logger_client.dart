import 'package:flutter/foundation.dart';
import 'logger_client.dart';

class ConsoleLoggerClient implements LoggerClient {
  const ConsoleLoggerClient();

  @override
  void debug(String message, {Map<String, dynamic>? context}) =>
      _write('DEBUG', message, context: context);

  @override
  void info(String message, {Map<String, dynamic>? context}) =>
      _write('INFO', message, context: context);

  @override
  void warning(String message, {Map<String, dynamic>? context}) =>
      _write('WARNING', message, context: context);

  @override
  void error(
    String message, {
    Map<String, dynamic>? context,
    Object? error,
    StackTrace? stackTrace,
  }) =>
      _write(
        'ERROR',
        message,
        context: context,
        error: error,
        stackTrace: stackTrace,
      );

  @override
  void fatal(
    String message, {
    Map<String, dynamic>? context,
    Object? error,
    StackTrace? stackTrace,
  }) =>
      _write(
        'FATAL',
        message,
        context: context,
        error: error,
        stackTrace: stackTrace,
      );

  void _write(
    String level,
    String message, {
    Map<String, dynamic>? context,
    Object? error,
    StackTrace? stackTrace,
  }) {
    debugPrint([
      '[$level] $message',
      ?context,
      ?error,
      ?stackTrace,
    ].join(' | '));
  }
}
