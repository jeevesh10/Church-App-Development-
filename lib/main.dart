import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/app_export.dart';
import 'core/utils/task_store.dart';
import 'core/utils/time_settings_store.dart';
import 'core/utils/theme_controller.dart';
import 'core/utils/service_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  // Initialize stores
  TaskStore.instance.initialize();
  await TimeSettingsStore.instance.initialize();
  await ThemeController.instance.load();
  await ServiceStore.instance.initialize();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ThemeController.instance,
      builder: (context, child) {
        return MaterialApp(
          theme: ThemeData(
            visualDensity: VisualDensity.standard,
            brightness: Brightness.light,
            primarySwatch: Colors.blue,
            primaryColor: const Color(0xFF2E6AFE),
            scaffoldBackgroundColor: Colors.white,
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              elevation: 0,
            ),
          ),
          darkTheme: ThemeData(
            visualDensity: VisualDensity.standard,
            brightness: Brightness.dark,
            primarySwatch: Colors.blue,
            primaryColor: const Color(0xFF2E6AFE),
            scaffoldBackgroundColor: const Color(0xFF121212),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF1E1E1E),
              foregroundColor: Colors.white,
              elevation: 0,
            ),
          ),
          themeMode: ThemeController.instance.mode,
          title: 'church',
          debugShowCheckedModeBanner: false,
          navigatorKey: NavigatorService.navigatorKey,
          initialRoute: AppRoutes.initialRoute,
          routes: AppRoutes.routes,
          onGenerateRoute: AppRoutes.onGenerateRoute,
        );
      },
    );
  }
}
