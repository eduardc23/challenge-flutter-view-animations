import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/breakpoints.dart';
import '../../core/models/trail.dart';
import '../../core/services/responsive_layout_service.dart';
import 'trail/trail_hero.dart';
import 'trail/trail_info.dart';

class ResponsiveScreenWidget extends StatelessWidget {
  final ResponsiveLayoutService? layoutService;
  final Trail trail;
  final Animation<double> entrance;
  final VoidCallback? onShowState;

  const ResponsiveScreenWidget({
    super.key,
    this.layoutService,
    this.trail = Trail.sample,
    this.entrance = kAlwaysCompleteAnimation,
    this.onShowState,
  });

  static const Offset _portraitEntrance = Offset(0, 48);
  static const Offset _landscapeEntrance = Offset(48, 0);

  static const double _maxInfoWidth = 640;

  static const Size _minInfoSize = Size(200, 80);

  @override
  Widget build(BuildContext context) {
    final service = layoutService ?? context.read<ResponsiveLayoutService>();
    final orientation = service.getOrientation(context);
    final aspectRatio = service.calculateAspectRatio(context);

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          if (size.width < _minInfoSize.width ||
              size.height < _minInfoSize.height) {
            return _buildHero();
          }
          return orientation == Orientation.portrait
              ? _buildPortraitLayout(size, aspectRatio)
              : _buildLandscapeLayout(size);
        },
      ),
    );
  }

  Widget _buildPortraitLayout(Size size, double aspectRatio) {
    final heroFactor = aspectRatio < 0.6 ? 0.45 : 0.35;
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(
            width: size.width,
            height: size.height * heroFactor,
            child: _buildHeroWithAction(),
          ),
          SafeArea(top: false, child: _buildInfo(size.width, _portraitEntrance)),
        ],
      ),
    );
  }

  Widget _buildLandscapeLayout(Size size) {
    final infoWidth = math.min(size.width * 0.5, _maxInfoWidth);
    return Row(
      children: [
        Expanded(child: _buildHeroWithAction()),
        SizedBox(
          width: infoWidth,
          child: SafeArea(
            left: false,
            child: SingleChildScrollView(
              child: _buildInfo(infoWidth, _landscapeEntrance),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeroWithAction() {
    return Stack(
      fit: StackFit.expand,
      children: [
        _buildHero(),
        if (onShowState != null)
          SafeArea(
            left: false,
            right: false,
            bottom: false,
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: IconButton.filledTonal(
                  onPressed: onShowState,
                  tooltip: 'Ver estado de la pantalla',
                  icon: const Icon(Icons.info_outline),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildHero() {
    return TrailHero(
      imageUrl: trail.imageUrl,
      semanticLabel: 'Foto de ${trail.name}',
      entrance: entrance,
    );
  }

  Widget _buildInfo(double availableWidth, Offset entranceOffset) {
    final spacing = _getSpacing(availableWidth);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxInfoWidth),
        child: Padding(
          padding: EdgeInsets.all(spacing),
          child: TrailInfo(
            trail: trail,
            spacing: spacing,
            entrance: entrance,
            entranceOffset: entranceOffset,
          ),
        ),
      ),
    );
  }

  double _getSpacing(double availableWidth) {
    if (availableWidth >= Breakpoints.expanded) return 32;
    if (availableWidth >= Breakpoints.medium) return 24;
    return 16;
  }
}
