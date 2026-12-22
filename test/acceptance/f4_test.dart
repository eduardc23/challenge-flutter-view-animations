import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reto/data/clients/performance_logger.dart';
import 'package:reto/data/clients/logger_client.dart';

class MockLoggerClient implements LoggerClient {
  String? lastMessage;
  String? lastLevel;
  bool shouldThrow = false;
  Exception? thrownException;

  @override
  void debug(String message, {Map<String, dynamic>? context}) {
    if (shouldThrow) {
      thrownException = Exception('Mock debug error');
      throw thrownException!;
    }
    lastMessage = message;
    lastLevel = 'debug';
  }

  @override
  void info(String message, {Map<String, dynamic>? context}) {
    if (shouldThrow) {
      thrownException = Exception('Mock info error');
      throw thrownException!;
    }
    lastMessage = message;
    lastLevel = 'info';
  }

  @override
  void warning(String message, {Map<String, dynamic>? context}) {
    if (shouldThrow) {
      thrownException = Exception('Mock warning error');
      throw thrownException!;
    }
    lastMessage = message;
    lastLevel = 'warning';
  }

  @override
  void error(
    String message, {
    Map<String, dynamic>? context,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (shouldThrow) {
      thrownException = Exception('Mock error');
      throw thrownException!;
    }
    lastMessage = message;
    lastLevel = 'error';
  }

  @override
  void fatal(
    String message, {
    Map<String, dynamic>? context,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (shouldThrow) {
      thrownException = Exception('Mock fatal error');
      throw thrownException!;
    }
    lastMessage = message;
    lastLevel = 'fatal';
  }
}

void main() {
  group('PerformanceLogger - f4 acceptance tests', () {
    test('Performance metrics are logged correctly', () {
      final mockLogger = MockLoggerClient();
      final performanceLogger = PerformanceLogger(mockLogger);

      performanceLogger.logRenderTime('TestWidget', const Duration(milliseconds: 150));

      expect(mockLogger.lastMessage, isNotNull);
      expect(mockLogger.lastMessage, contains('TestWidget'));
      expect(mockLogger.lastMessage, contains('150'));
      expect(mockLogger.lastMessage, contains('ms'));
      expect(mockLogger.lastLevel, equals('info'));
    });

    test('Logging handles errors gracefully', () {
      final mockLogger = MockLoggerClient();
      mockLogger.shouldThrow = true;
      final performanceLogger = PerformanceLogger(mockLogger);

      expect(
        () => performanceLogger.logRenderTime('TestWidget', const Duration(milliseconds: 100)),
        returnsNormally,
      );
    });
  });
}