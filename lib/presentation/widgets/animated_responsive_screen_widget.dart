import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';
import '../../core/models/app_state.dart';
import '../../core/services/animation_controller_service.dart';
import '../../core/services/responsive_layout_service.dart';
import 'responsive_screen_widget.dart';
import 'state_panel_sheet.dart';

class AnimatedResponsiveScreenWidget extends StatefulWidget {
  final AnimationControllerService? animationService;
  final ResponsiveLayoutService? layoutService;

  const AnimatedResponsiveScreenWidget({
    super.key,
    this.animationService,
    this.layoutService,
  });

  @override
  State<AnimatedResponsiveScreenWidget> createState() =>
      _AnimatedResponsiveScreenWidgetState();
}

class _AnimatedResponsiveScreenWidgetState
    extends State<AnimatedResponsiveScreenWidget>
    with TickerProviderStateMixin {
  static const Duration _entranceDuration = Duration(milliseconds: 800);

  late final AnimationControllerService _animationService;
  late final ResponsiveLayoutService _layoutService;
  late final AppState? _appState;
  AnimationController? _animationController;
  Animation<double> _animation = kAlwaysCompleteAnimation;
  Orientation? _previousOrientation;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _animationService =
        widget.animationService ?? context.read<AnimationControllerService>();
    _layoutService =
        widget.layoutService ?? context.read<ResponsiveLayoutService>();
    _appState = context.read<AppState?>();
    _initializeAnimation();
  }

  void _initializeAnimation() {
    try {
      final controller = _animationService.createController(
        this,
        duration: _entranceDuration,
      );
      _animationController = controller;
      controller
        ..value = 1
        ..addListener(_handleAnimationTick);
      _animation = controller;
      _hasError = false;
    } catch (error, stackTrace) {
      _handleAnimationError(error, stackTrace);
    }
  }

  void _handleAnimationError(Object error, StackTrace stackTrace) {
    _disposeController();
    _animation = kAlwaysCompleteAnimation;
    _hasError = true;
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'reto',
        context: ErrorDescription('al animar el cambio de orientación'),
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final orientation = _layoutService.getOrientation(context);
    final hasRotated =
        _previousOrientation != null && _previousOrientation != orientation;
    _previousOrientation = orientation;
    if (hasRotated) _startAnimation();
    _scheduleStateSync(orientation, MediaQuery.sizeOf(context));
  }

  void _scheduleStateSync(Orientation orientation, Size screenSize) {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _appState
        ?..updateScreenSize(screenSize)
        ..updateOrientation(orientation);
      _syncAnimationState();
    });
  }

  void _handleAnimationTick() {
    final isBuilding = SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks;
    if (!isBuilding) _syncAnimationState();
  }

  void _syncAnimationState() {
    _appState?.updateAnimationProgress(_animation.value);
    if (!_animation.isAnimating) _appState?.finishAnimation();
  }

  void _startAnimation() {
    final controller = _animationController;
    if (controller == null) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      controller.value = 1;
      return;
    }
    try {
      _animationService.handleOrientationChange(controller);
    } catch (error, stackTrace) {
      _handleAnimationError(error, stackTrace);
    }
  }

  void _retryAnimation() {
    setState(_initializeAnimation);
    _startAnimation();
  }

  void _disposeController() {
    final controller = _animationController;
    _animationController = null;
    if (controller != null) _animationService.disposeController(controller);
  }

  @override
  void dispose() {
    _disposeController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ResponsiveScreenWidget(
          layoutService: _layoutService,
          entrance: _animation,
          onShowState: _appState == null
              ? null
              : () => StatePanelSheet.show(context),
        ),
        if (_hasError)
          Align(
            alignment: Alignment.bottomCenter,
            child: _buildErrorBar(),
          ),
      ],
    );
  }

  Widget _buildErrorBar() {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.errorContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'La animación no está disponible.',
                  style: TextStyle(color: colors.onErrorContainer),
                ),
              ),
              TextButton(
                onPressed: _retryAnimation,
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
