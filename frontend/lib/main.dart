import 'package:flutter/material.dart';
import 'services/api.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

final themeMode = ValueNotifier<ThemeMode>(ThemeMode.light);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Api.init();
  themeMode.value = Api.savedDark ? ThemeMode.dark : ThemeMode.light;
  runApp(const StudentHousingApp());
}

class StudentHousingApp extends StatelessWidget {
  const StudentHousingApp({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<ThemeMode>(
        valueListenable: themeMode,
        builder: (_, mode, __) => MaterialApp(
          title: 'Student Housing',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: mode,
          home: const SplashScreen(),
        ),
      );
}
