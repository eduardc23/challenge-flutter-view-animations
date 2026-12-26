import 'package:material_ui/material_ui.dart';

import '../../../core/models/trail.dart';
import 'staggered_entrance.dart';

class TrailInfo extends StatelessWidget {
  final Trail trail;
  final double spacing;
  final Animation<double> entrance;
  final Offset entranceOffset;

  const TrailInfo({
    super.key,
    required this.trail,
    required this.spacing,
    this.entrance = kAlwaysCompleteAnimation,
    this.entranceOffset = Offset.zero,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _entrance(
          0,
          Text(
            trail.name,
            style: theme.textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 8),
        _entrance(1, _buildSummary()),
        SizedBox(height: spacing),
        _buildStats(),
        SizedBox(height: spacing),
        _entrance(6, _buildDescription(theme)),
        SizedBox(height: spacing),
        _entrance(7, _buildItinerary(theme)),
      ],
    );
  }

  Widget _entrance(int order, Widget child) {
    return StaggeredEntrance(
      animation: entrance,
      order: order,
      beginOffset: entranceOffset,
      child: child,
    );
  }

  Widget _buildSummary() {
    return Column(
      children: [
        _IconLabel(icon: Icons.place_outlined, label: trail.location),
        const SizedBox(height: 4),
        _IconLabel(
          icon: Icons.star_rounded,
          label: '${_decimal(trail.rating)} (${trail.reviewCount} reseñas)',
        ),
      ],
    );
  }

  Widget _buildDescription(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Sobre la ruta', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(trail.description, style: theme.textTheme.bodyLarge),
      ],
    );
  }

  Widget _buildItinerary(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Itinerario', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        for (final stop in trail.stops) _StopRow(stop: stop),
      ],
    );
  }

  Widget _buildStats() {
    final hours = trail.duration.inHours;
    final minutes = trail.duration.inMinutes.remainder(60);
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 8.0;
        final minTileWidth = MediaQuery.textScalerOf(context).scale(120);
        final columns = constraints.maxWidth >= minTileWidth * 4 + gap * 3
            ? 4
            : constraints.maxWidth >= minTileWidth * 2 + gap
                ? 2
                : 1;
        final tileWidth =
            ((constraints.maxWidth - gap * (columns - 1)) / columns)
                .floorToDouble();
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final (index, (icon, value, label)) in [
              (Icons.route, '${_decimal(trail.distanceKm)} km', 'Distancia'),
              (Icons.trending_up, '${trail.elevationGainM} m', 'Desnivel'),
              (Icons.schedule, '$hours h $minutes min', 'Duración'),
              (Icons.terrain, trail.difficulty, 'Dificultad'),
            ].indexed)
              SizedBox(
                width: tileWidth,
                child: _entrance(
                  2 + index,
                  _StatTile(icon: icon, value: value, label: label),
                ),
              ),
          ],
        );
      },
    );
  }
}

String _decimal(double value) =>
    value.toStringAsFixed(1).replaceFirst('.', ',');

class _IconLabel extends StatelessWidget {
  final IconData icon;
  final String label;

  const _IconLabel({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(height: 8),
          Text(value, style: theme.textTheme.titleMedium),
          Text(
            label,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _StopRow extends StatelessWidget {
  final TrailStop stop;

  const _StopRow({required this.stop});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(Icons.flag_outlined, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(stop.name, style: theme.textTheme.bodyLarge),
                Text(
                  'Km ${_decimal(stop.distanceKm)}',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
