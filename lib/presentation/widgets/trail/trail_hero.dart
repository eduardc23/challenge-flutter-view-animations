import 'package:material_ui/material_ui.dart';

class TrailHero extends StatelessWidget {
  final String imageUrl;
  final String semanticLabel;
  final Animation<double> entrance;

  const TrailHero({
    super.key,
    required this.imageUrl,
    required this.semanticLabel,
    this.entrance = kAlwaysCompleteAnimation,
  });

  static final Animatable<double> _fade = CurveTween(
    curve: const Interval(0, 0.35, curve: Curves.easeOut),
  );
  static final Animatable<double> _zoom = Tween<double>(
    begin: 1.25,
    end: 1,
  ).chain(CurveTween(curve: Curves.easeOutCubic));

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox.expand(
      child: ColoredBox(
        color: colors.surfaceContainerHighest,
        child: ClipRect(
          child: FadeTransition(
            opacity: entrance.drive(_fade),
            child: ScaleTransition(
              scale: entrance.drive(_zoom),
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                semanticLabel: semanticLabel,
                errorBuilder: (_, _, _) => Center(
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
