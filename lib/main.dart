import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/models/app_state.dart';
import 'core/services/responsive_layout_service.dart';
import 'core/services/animation_controller_service.dart';
import 'core/services/declarative_ui_builder.dart';
import 'data/clients/animation_performance_monitor.dart';
import 'data/clients/console_logger_client.dart';
import 'data/clients/performance_logger.dart';
import 'presentation/widgets/animated_responsive_screen_widget.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
        Provider(create: (_) => ResponsiveLayoutService()),
        Provider(create: (_) => AnimationControllerService()),
        Provider(create: (_) => DeclarativeUIBuilder()),
        if (kProfileMode)
          Provider(
            lazy: false,
            create: (context) => AnimationPerformanceMonitor(
              context.read<AppState>(),
              PerformanceLogger(const ConsoleLoggerClient()),
            )..start(),
            dispose: (_, monitor) => monitor.stop(),
          ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const AnimatedResponsiveScreenWidget(),
    );
  }
}