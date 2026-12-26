import 'package:material_ui/material_ui.dart';

class StaggeredEntrance extends StatelessWidget {
  final Animation<double> animation;
  final int order;
  final Offset beginOffset;
  final Widget child;

  const StaggeredEntrance({
    super.key,
    required this.animation,
    required this.order,
    required this.beginOffset,
    required this.child,
  });

  static const double _firstStart = 0.1;
  static const double _step = 0.06;
  static const double _length = 0.45;

  @override
  Widget build(BuildContext context) {
    final start = (_firstStart + order * _step).clamp(0.0, 1.0 - _length);
    final progress = animation.drive(
      CurveTween(
        curve: Interval(start, start + _length, curve: Curves.easeOutCubic),
      ),
    );
    return FadeTransition(
      opacity: progress,
      child: AnimatedBuilder(
        animation: progress,
        builder: (context, child) => Transform.translate(
          offset: beginOffset * (1 - progress.value),
          child: child,
        ),
        child: child,
      ),
    );
  }
}
