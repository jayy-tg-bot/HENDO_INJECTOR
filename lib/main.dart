import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'state/app_state.dart';
import 'theme/hc_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/home_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: HC.bg,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const HendoInjectorApp());
}

class HendoInjectorApp extends StatelessWidget {
  const HendoInjectorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState(),
      child: MaterialApp(
        title: 'Hendo Injector',
        debugShowCheckedModeBanner: false,
        theme: buildHendoTheme(),
        home: const SplashScreen(),
        routes: {'/home': (_) => const HomeShell()},
      ),
    );
  }
}
