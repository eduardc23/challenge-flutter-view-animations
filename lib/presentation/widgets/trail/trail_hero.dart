import 'package:flutter/material.dart';

class TrailHero extends StatelessWidget {
  final String imageUrl;
  final String semanticLabel;

  const TrailHero({
    super.key,
    required this.imageUrl,
    required this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox.expand(
      child: ColoredBox(
        color: colors.surfaceContainerHighest,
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
    );
  }
}
