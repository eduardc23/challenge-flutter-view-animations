import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reto/core/models/trail.dart';
import 'package:reto/core/services/animation_controller_service.dart';
import 'package:reto/core/services/responsive_layout_service.dart';
import 'package:reto/presentation/widgets/animated_responsive_screen_widget.dart';
import 'package:reto/presentation/widgets/trail/trail_hero.dart';

class _FailingOnceService extends AnimationControllerService {
  bool _shouldFail = true;

  @override
  AnimationController createController(
    TickerProvider vsync, {
    Duration? duration,
    Curve? curve,
  }) {
    if (_shouldFail) {
      _shouldFail = false;
      throw StateError('fallo simulado');
    }
    return super.createController(vsync, duration: duration, curve: curve);
  }
}

void main() {
  const portrait = Size(390, 844);
  const landscape = Size(844, 390);

  Future<void> pumpScreen(
    WidgetTester tester,
    AnimationControllerService service,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = portrait;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: AnimatedResponsiveScreenWidget(
          animationService: service,
          layoutService: ResponsiveLayoutService(),
        ),
      ),
    );
  }

  Future<void> rotate(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    await tester.pump();
  }

  double fadeOf(WidgetTester tester, Finder finder) => tester
      .widget<FadeTransition>(
        find.ancestor(of: finder, matching: find.byType(FadeTransition)).first,
      )
      .opacity
      .value;

  double opacity(WidgetTester tester) =>
      fadeOf(tester, find.text(Trail.sample.name));

  double heroScale(WidgetTester tester) => tester
      .widget<ScaleTransition>(
        find.descendant(
          of: find.byType(TrailHero),
          matching: find.byType(ScaleTransition),
        ),
      )
      .scale
      .value;

  Offset position(WidgetTester tester) =>
      tester.getTopLeft(find.text(Trail.sample.name));

  testWidgets('no anima al abrir la pantalla', (tester) async {
    await pumpScreen(tester, AnimationControllerService());
    expect(opacity(tester), 1);
    expect(heroScale(tester), 1);
    await tester.pump(const Duration(milliseconds: 100));
    expect(opacity(tester), 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('anima al girar en ambos sentidos', (tester) async {
    await pumpScreen(tester, AnimationControllerService());

    await rotate(tester, landscape);
    final landscapeStart = position(tester);
    expect(opacity(tester), 0);
    expect(heroScale(tester), 1.25);
    await tester.pumpAndSettle();
    expect(landscapeStart - position(tester), const Offset(48, 0));
    expect(opacity(tester), 1);
    expect(heroScale(tester), 1);

    await rotate(tester, portrait);
    final portraitStart = position(tester);
    expect(opacity(tester), 0);
    await tester.pumpAndSettle();
    expect(portraitStart - position(tester), const Offset(0, 48));
    expect(opacity(tester), 1);
  });

  testWidgets('el contenido entra en cascada', (tester) async {
    await pumpScreen(tester, AnimationControllerService());
    await rotate(tester, landscape);
    await tester.pump(const Duration(milliseconds: 430));

    final opacities = [
      for (final text in [
        Trail.sample.name,
        Trail.sample.location,
        'Distancia',
        'Desnivel',
        'Duración',
        'Dificultad',
        'Sobre la ruta',
        'Itinerario',
      ])
        fadeOf(tester, find.text(text)),
    ];
    for (var i = 1; i < opacities.length; i++) {
      expect(opacities[i], lessThan(opacities[i - 1]), reason: 'bloque $i');
    }

    await tester.pumpAndSettle();
    expect(fadeOf(tester, find.text('Itinerario')), 1);
  });

  testWidgets('soporta giros antes de que termine la animación',
      (tester) async {
    final service = AnimationControllerService();
    await pumpScreen(tester, service);
    for (final size in [landscape, portrait, landscape, portrait, landscape]) {
      await rotate(tester, size);
      await tester.pump(const Duration(milliseconds: 60));
    }
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(opacity(tester), 1);
    expect(heroScale(tester), 1);
    expect(service.activeControllerCount, 1);
  });

  testWidgets('no anima si solo cambia el tamaño', (tester) async {
    await pumpScreen(tester, AnimationControllerService());
    await rotate(tester, const Size(500, 900));
    expect(opacity(tester), 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('respeta la opción de reducir movimiento', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
    );
    await pumpScreen(tester, AnimationControllerService());
    await rotate(tester, landscape);
    expect(opacity(tester), 1);
    expect(heroScale(tester), 1);
  });

  testWidgets('libera el controlador al salir', (tester) async {
    final service = AnimationControllerService();
    await pumpScreen(tester, service);
    await rotate(tester, landscape);
    await tester.pumpWidget(const SizedBox());
    expect(service.activeControllerCount, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('si la animación falla muestra el contenido y deja reintentar',
      (tester) async {
    await pumpScreen(tester, _FailingOnceService());
    expect(tester.takeException(), isStateError);
    expect(opacity(tester), 1);

    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('Reintentar'), findsNothing);

    await rotate(tester, landscape);
    expect(opacity(tester), 0);
    await tester.pumpAndSettle();
    expect(opacity(tester), 1);
  });

  testWidgets('el servicio pausa, reanuda y reinicia', (tester) async {
    final service = AnimationControllerService();
    final controller = service.createController(tester);
    service.handleOrientationChange(controller);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    service.pauseController(controller);
    expect(controller.value, closeTo(0.5, 0.01));
    expect(service.isAnimating(controller), isFalse);

    service.resumeController(controller);
    await tester.pumpAndSettle();
    expect(controller.value, 1);

    service.resetController(controller);
    expect(controller.value, 0);

    service.disposeAllControllers();
    service.disposeController(controller);
    expect(service.activeControllerCount, 0);
  });
}
