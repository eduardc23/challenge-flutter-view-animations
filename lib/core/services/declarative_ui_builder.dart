import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import '../constants/breakpoints.dart';
import '../models/app_state.dart';

class DeclarativeUIBuilder {
  Widget buildFromState(AppState state) {
    return _isValid(state) ? _buildPanel(state) : _buildErrorState();
  }

  bool _isValid(AppState state) {
    final size = state.screenSize;
    return size.isFinite && !size.isEmpty && state.animationProgress.isFinite;
  }

  Widget _buildPanel(AppState state) {
    return Container(
      constraints: BoxConstraints(
        maxWidth: math.min(state.screenSize.width, Breakpoints.medium),
      ),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _PanelTitle(),
          const SizedBox(height: 16),
          _buildScreenInfo(state),
          const SizedBox(height: 16),
          _AnimationIndicator(
            isActive: state.isAnimationActive,
            progress: state.animationProgress.clamp(0.0, 1.0),
          ),
        ],
      ),
    );
  }

  Widget _buildScreenInfo(AppState state) {
    final size = state.screenSize;
    final isLandscape = state.orientation == Orientation.landscape;
    final items = [
      _InfoItem(
        icon: isLandscape
            ? Icons.stay_current_landscape
            : Icons.stay_current_portrait,
        label: 'Orientación',
        value: isLandscape ? 'Landscape' : 'Portrait',
      ),
      _InfoItem(
        icon: Icons.straighten,
        label: 'Tamaño',
        value: '${size.width.round()} × ${size.height.round()}',
      ),
      _InfoItem(
        icon: Icons.aspect_ratio,
        label: 'Proporción',
        value: size.aspectRatio.toStringAsFixed(2).replaceFirst('.', ','),
      ),
    ];
    return isLandscape
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [for (final item in items) Expanded(child: item)],
          )
        : Column(children: items);
  }

  Widget _buildErrorState() {
    return Container(
      constraints: const BoxConstraints(maxWidth: Breakpoints.medium),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: const _InfoItem(
        icon: Icons.warning_amber_rounded,
        label: 'Estado no válido',
        value: 'No hay datos de la pantalla',
      ),
    );
  }
}

class _PanelTitle extends StatelessWidget {
  const _PanelTitle();

  @override
  Widget build(BuildContext context) {
    return Text(
      'Estado de la pantalla',
      style: Theme.of(context).textTheme.titleLarge,
    );
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                Text(value, style: theme.textTheme.titleMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimationIndicator extends StatelessWidget {
  final bool isActive;
  final double progress;

  const _AnimationIndicator({required this.isActive, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isActive
              ? 'Animación en curso: ${(progress * 100).round()} %'
              : 'Animación en reposo',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(value: progress),
      ],
    );
  }
}
