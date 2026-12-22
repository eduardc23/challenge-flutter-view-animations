import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/models/app_state.dart';
import 'core/services/responsive_layout_service.dart';
import 'core/services/animation_controller_service.dart';
import 'core/services/declarative_ui_builder.dart';
import 'presentation/widgets/responsive_screen_widget.dart';
import 'presentation/widgets/animated_responsive_screen_widget.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
        Provider(create: (_) => ResponsiveLayoutService()),
        Provider(create: (_) => AnimationControllerService()),
        Provider(create: (_) => DeclarativeUIBuilder()),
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
      home: const ResponsiveScreenWidget(),
    );
  }
}