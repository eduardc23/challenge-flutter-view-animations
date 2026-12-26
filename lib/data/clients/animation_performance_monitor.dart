import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/scheduler.dart';
import '../../core/models/app_state.dart';
import 'performance_logger.dart';

class AnimationPerformanceMonitor {
  static const Duration frameBudget = Duration(microseconds: 16667);
  static const Duration _reportDelay = Duration(milliseconds: 300);

  final AppState _state;
  final PerformanceLogger _logger;
  final List<FrameTiming> _frames = [];
  bool _isRecording = false;
  Timer? _reportTimer;

  AnimationPerformanceMonitor(this._state, this._logger);

  void start() {
    _state.addListener(_handleStateChange);
    SchedulerBinding.instance.addTimingsCallback(_handleTimings);
  }

  void stop() {
    _state.removeListener(_handleStateChange);
    SchedulerBinding.instance.removeTimingsCallback(_handleTimings);
    _reportTimer?.cancel();
  }

  void _handleStateChange() {
    if (_state.isAnimationActive && !_isRecording) {
      _reportTimer?.cancel();
      _frames.clear();
      _isRecording = true;
    } else if (!_state.isAnimationActive && _isRecording) {
      _reportTimer?.cancel();
      _reportTimer = Timer(_reportDelay, _report);
    }
  }

  void _handleTimings(List<FrameTiming> timings) {
    if (_isRecording) _frames.addAll(timings);
  }

  void _report() {
    _isRecording = false;
    if (_frames.isEmpty) return;

    final builds = [for (final frame in _frames) frame.buildDuration];
    final rasters = [for (final frame in _frames) frame.rasterDuration];
    final dropped = _frames.map(_workDuration).where((d) => d > frameBudget);

    _logger
      ..logPerformanceMetric('Frames', _frames.length.toDouble(), 'frames')
      ..logPerformanceMetric('Build promedio', averageMs(builds), 'ms')
      ..logPerformanceMetric('Build p90', percentileMs(builds, 0.9), 'ms')
      ..logPerformanceMetric('Build máximo', percentileMs(builds, 1), 'ms')
      ..logPerformanceMetric('Raster promedio', averageMs(rasters), 'ms')
      ..logPerformanceMetric('Raster p90', percentileMs(rasters, 0.9), 'ms')
      ..logPerformanceMetric('Raster máximo', percentileMs(rasters, 1), 'ms')
      ..logPerformanceMetric(
        'Frames perdidos',
        dropped.length.toDouble(),
        'frames',
      );
    dropped.forEach(_logger.logFrameDrop);

    final imageCache = PaintingBinding.instance.imageCache;
    _logger.logMemoryUsage(
      imageCache.currentSizeBytes,
      imageCache.maximumSizeBytes,
    );
  }

  Duration _workDuration(FrameTiming frame) {
    if (kIsWeb) return frame.buildDuration + frame.rasterDuration;
    return frame.buildDuration > frame.rasterDuration
        ? frame.buildDuration
        : frame.rasterDuration;
  }

  @visibleForTesting
  static double averageMs(List<Duration> values) {
    final total = values.fold(0, (sum, value) => sum + value.inMicroseconds);
    return total / values.length / 1000;
  }

  @visibleForTesting
  static double percentileMs(List<Duration> values, double percentile) {
    final sorted = [...values]..sort();
    final index = math.max(0, (sorted.length * percentile).ceil() - 1);
    return sorted[index].inMicroseconds / 1000;
  }
}
