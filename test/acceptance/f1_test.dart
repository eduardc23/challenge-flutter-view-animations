import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reto/core/services/responsive_layout_service.dart';
import 'package:reto/presentation/widgets/responsive_screen_widget.dart';

class MockScreenData {
  final Size size;
  final double devicePixelRatio;
  final Orientation orientation;

  MockScreenData({
    required this.size,
    required this.devicePixelRatio,
    required this.orientation,
  });
}

class FakeBuildContext implements BuildContext {
  final MockScreenData mockScreenData;

  FakeBuildContext(this.mockScreenData);

  /// MediaQuery que expone los datos simulados de pantalla.
  MediaQuery get _mediaQuery => MediaQuery(
        data: _FakeMediaQueryData(
          size: mockScreenData.size,
          devicePixelRatio: mockScreenData.devicePixelRatio,
          orientation: mockScreenData.orientation,
        ),
        child: const SizedBox.shrink(),
      );

  /// `debugCheckHasMediaQuery` acepta el contexto si su widget es un MediaQuery.
  @override
  Widget get widget => _mediaQuery;

  /// `MediaQuery.of(context)` resuelve los datos por esta via.
  @override
  T? dependOnInheritedWidgetOfExactType<T extends InheritedWidget>({Object? aspect}) {
    if (T == MediaQuery) {
      return _mediaQuery as T;
    }
    return null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeMediaQueryData implements MediaQueryData {
  @override
  final Size size;
  @override
  final double devicePixelRatio;
  @override
  final Orientation orientation;

  _FakeMediaQueryData({
    required this.size,
    required this.devicePixelRatio,
    required this.orientation,
  });

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockResponsiveLayoutService extends ResponsiveLayoutService {
  double? mockAspectRatio;
  Orientation? mockOrientation;

  @override
  double calculateAspectRatio(BuildContext context) {
    return mockAspectRatio ?? 1.0;
  }

  @override
  Orientation getOrientation(BuildContext context) {
    return mockOrientation ?? Orientation.portrait;
  }
}

void main() {
  group('ResponsiveLayoutService - f1 acceptance tests', () {
    test('Responsive layout adapts to portrait mode', () {
      final service = ResponsiveLayoutService();
      final context = FakeBuildContext(MockScreenData(
        size: const Size(400, 800),
        devicePixelRatio: 2.0,
        orientation: Orientation.portrait,
      ));

      final aspectRatio = service.calculateAspectRatio(context);

      expect(aspectRatio, greaterThan(0));
      expect(aspectRatio, lessThanOrEqualTo(1.0));
    });

    test('Responsive layout adapts to landscape mode', () {
      final service = ResponsiveLayoutService();
      final context = FakeBuildContext(MockScreenData(
        size: const Size(800, 400),
        devicePixelRatio: 2.0,
        orientation: Orientation.landscape,
      ));

      final aspectRatio = service.calculateAspectRatio(context);

      expect(aspectRatio, greaterThan(0));
      expect(aspectRatio, greaterThanOrEqualTo(1.0));
    });

    test('Responsive layout fails gracefully when screen dimensions are extreme (e.g., 0x0)', () {
      final service = ResponsiveLayoutService();
      final context = FakeBuildContext(MockScreenData(
        size: const Size(0, 0),
        devicePixelRatio: 2.0,
        orientation: Orientation.portrait,
      ));

      final aspectRatio = service.calculateAspectRatio(context);

      expect(aspectRatio, equals(1.0));
    });

    test('Responsive layout handles high-density screens', () {
      final service = ResponsiveLayoutService();
      final context = FakeBuildContext(MockScreenData(
        size: const Size(1920, 1080),
        devicePixelRatio: 4.0,
        orientation: Orientation.landscape,
      ));

      final aspectRatio = service.calculateAspectRatio(context);

      expect(aspectRatio, greaterThan(0));
      expect(aspectRatio, lessThanOrEqualTo(2.0));
    });

    test('Responsive layout handles low-density screens', () {
      final service = ResponsiveLayoutService();
      final context = FakeBuildContext(MockScreenData(
        size: const Size(240, 320),
        devicePixelRatio: 0.75,
        orientation: Orientation.portrait,
      ));

      final aspectRatio = service.calculateAspectRatio(context);

      expect(aspectRatio, greaterThan(0));
      expect(aspectRatio, lessThanOrEqualTo(1.0));
    });
  });

  group('ResponsiveScreenWidget - f1 acceptance tests', () {
    testWidgets('Widget renders correctly in portrait mode', (tester) async {
      final mockService = MockResponsiveLayoutService();
      mockService.mockAspectRatio = 0.5;
      mockService.mockOrientation = Orientation.portrait;

      final widget = ResponsiveScreenWidget(
        layoutService: mockService,
      );

      await WidgetTesterHelper.pumpTestableWidget(tester, widget);

      expect(find.byType(ResponsiveScreenWidget), findsOneWidget);
    });

    testWidgets('Widget renders correctly in landscape mode', (tester) async {
      final mockService = MockResponsiveLayoutService();
      mockService.mockAspectRatio = 2.0;
      mockService.mockOrientation = Orientation.landscape;

      final widget = ResponsiveScreenWidget(
        layoutService: mockService,
      );

      await WidgetTesterHelper.pumpTestableWidget(tester, widget);

      expect(find.byType(ResponsiveScreenWidget), findsOneWidget);
    });

    testWidgets('Widget handles orientation change', (tester) async {
      final mockService = MockResponsiveLayoutService();
      mockService.mockAspectRatio = 1.0;
      mockService.mockOrientation = Orientation.portrait;

      final widget = ResponsiveScreenWidget(
        layoutService: mockService,
      );

      await WidgetTesterHelper.pumpTestableWidget(tester, widget);

      expect(find.byType(ResponsiveScreenWidget), findsOneWidget);

      mockService.mockOrientation = Orientation.landscape;
      mockService.mockAspectRatio = 2.0;

      tester.view.physicalSize = const Size(800, 400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);

      await tester.pump();

      expect(find.byType(ResponsiveScreenWidget), findsOneWidget);
    });
  });
}

class WidgetTesterHelper {
  static Future<void> pumpTestableWidget(WidgetTester tester, Widget widget) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: widget),
      ),
    );
  }
}
