import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reto/core/models/app_state.dart';
import 'package:reto/core/services/animation_controller_service.dart';
import 'package:reto/core/services/declarative_ui_builder.dart';
import 'package:reto/core/services/responsive_layout_service.dart';
import 'package:reto/main.dart';

class _InvalidProgressState extends AppState {
  @override
  Size get screenSize => const Size(390, 844);

  @override
  double get animationProgress => double.nan;
}

void main() {
  const portrait = Size(390, 844);
  const landscape = Size(844, 390);

  group('DeclarativeUIBuilder', () {
    Future<void> pumpState(WidgetTester tester, AppState state) {
      return tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: state,
              builder: (_, _) => DeclarativeUIBuilder().buildFromState(state),
            ),
          ),
        ),
      );
    }

    testWidgets('muestra lo que dice el estado y reacciona a sus cambios',
        (tester) async {
      final state = AppState()..updateScreenSize(portrait);
      await pumpState(tester, state);
      expect(find.text('Portrait'), findsOneWidget);
      expect(find.text('390 × 844'), findsOneWidget);
      expect(find.text('0,46'), findsOneWidget);
      expect(find.text('Animación en reposo'), findsOneWidget);

      state
        ..updateScreenSize(landscape)
        ..updateOrientation(Orientation.landscape)
        ..updateAnimationProgress(0.4);
      await tester.pump();
      expect(find.text('Landscape'), findsOneWidget);
      expect(find.text('844 × 390'), findsOneWidget);
      expect(find.text('Animación en curso: 40 %'), findsOneWidget);
    });

    testWidgets('avisa si el estado no es válido', (tester) async {
      for (final state in [
        AppState(),
        AppState()..updateScreenSize(const Size(-10, 200)),
        AppState()..updateScreenSize(Size.infinite),
        _InvalidProgressState(),
      ]) {
        await pumpState(tester, state);
        expect(find.text('No hay datos de la pantalla'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('Panel en la app', () {
    Future<AppState> pumpApp(WidgetTester tester, Size size) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      final state = AppState();
      addTearDown(state.dispose);
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: state),
            Provider(create: (_) => ResponsiveLayoutService()),
            Provider(create: (_) => AnimationControllerService()),
            Provider(create: (_) => DeclarativeUIBuilder()),
          ],
          child: const MyApp(),
        ),
      );
      await tester.pumpAndSettle();
      return state;
    }

    testWidgets('al girar con el panel abierto se actualiza en vivo',
        (tester) async {
      final state = await pumpApp(tester, portrait);
      await tester.tap(find.byIcon(Icons.info_outline));
      await tester.pumpAndSettle();
      expect(find.text('Portrait'), findsOneWidget);

      tester.view.physicalSize = landscape;
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(state.isAnimationActive, isTrue);
      expect(state.animationProgress, inExclusiveRange(0, 1));
      await tester.pump();
      expect(find.text('Landscape'), findsOneWidget);
      expect(find.text('844 × 390'), findsOneWidget);
      expect(find.textContaining('Animación en curso'), findsOneWidget);

      await tester.pumpAndSettle();
      expect(state.isAnimationActive, isFalse);
      expect(state.animationProgress, 1);
      expect(find.text('Animación en reposo'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('abrir la app en landscape no marca una animación',
        (tester) async {
      final state = await pumpApp(tester, landscape);
      expect(state.orientation, Orientation.landscape);
      expect(state.screenSize, landscape);
      expect(state.isAnimationActive, isFalse);
    });

    testWidgets('con "reducir movimiento" el estado cambia sin animación',
        (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final state = await pumpApp(tester, portrait);
      tester.view.physicalSize = landscape;
      await tester.pump();
      expect(state.orientation, Orientation.landscape);
      expect(state.isAnimationActive, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('no desborda con pantallas pequeñas ni texto grande',
        (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(tester, const Size(320, 480));
      await tester.tap(find.byIcon(Icons.info_outline));
      await tester.pumpAndSettle();
      for (final size in const [
        Size(480, 320),
        Size(240, 240),
        Size(180, 160),
        Size(40, 40),
        Size(0, 0),
        Size(3840, 2160),
      ]) {
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$size');
      }
    });
  });
}
