import 'package:material_ui/material_ui.dart';

class AnimationControllerService {
  static const Duration defaultDuration = Duration(milliseconds: 300);
  static const Curve defaultCurve = Curves.easeInOut;

  final Map<AnimationController, Curve> _activeControllers = {};

  AnimationController createController(
    TickerProvider vsync, {
    Duration? duration,
    Curve? curve,
  }) {
    final controller = AnimationController(
      vsync: vsync,
      duration: duration ?? defaultDuration,
    );
    _activeControllers[controller] = curve ?? defaultCurve;
    return controller;
  }

  void disposeController(AnimationController controller) {
    if (_activeControllers.remove(controller) == null) return;
    controller.dispose();
  }

  void disposeAllControllers() {
    _activeControllers.keys.toList().forEach(disposeController);
  }

  bool isAnimating(AnimationController controller) {
    return controller.isAnimating;
  }

  void pauseController(AnimationController controller) {
    controller.stop(canceled: false);
  }

  void resumeController(AnimationController controller) {
    if (!controller.isCompleted) controller.forward();
  }

  void resetController(AnimationController controller) {
    controller.reset();
  }

  void handleOrientationChange(AnimationController controller) {
    controller.forward(from: 0);
  }

  Animation<double> createCurvedAnimation(
    AnimationController controller, {
    Curve? forwardCurve,
    Curve? reverseCurve,
  }) {
    return CurvedAnimation(
      parent: controller,
      curve: forwardCurve ?? _activeControllers[controller] ?? defaultCurve,
      reverseCurve: reverseCurve,
    );
  }

  int get activeControllerCount => _activeControllers.length;
}
