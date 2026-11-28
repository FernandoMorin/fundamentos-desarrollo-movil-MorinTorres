import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:p2_actividad3/colores.dart';
import 'package:p2_actividad3/pantallas/login.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://wofmztvcazqlljwsexxk.supabase.co',
    publishableKey: 'sb_publishable_3DVaZhiZtdQF1VvWR6moWQ_oIBVFvwp',
  );
  final modoGuardado = await AdaptiveTheme.getThemeMode();
  runApp(MainApp(modoGuardado: modoGuardado));
}

class MainApp extends StatelessWidget {
  const MainApp({super.key, this.modoGuardado});

  final AdaptiveThemeMode? modoGuardado;

  @override
  Widget build(BuildContext context) {
    return AdaptiveTheme(
      light: ThemeData(colorScheme: .fromSeed(seedColor: azul)),
      dark: ThemeData(
        colorScheme: .fromSeed(seedColor: azul, brightness: Brightness.dark),
      ),
      initial: modoGuardado ?? AdaptiveThemeMode.system,
      builder: (claro, oscuro) => MaterialApp(
        title: 'Pizzería',
        debugShowCheckedModeBanner: false,
        theme: claro,
        darkTheme: oscuro,
        builder: (context, child) => ResponsiveBreakpoints.builder(
          child: child!,
          breakpoints: const [
            Breakpoint(start: 0, end: 600, name: MOBILE),
            Breakpoint(start: 601, end: 1000, name: TABLET),
            Breakpoint(start: 1001, end: double.infinity, name: DESKTOP),
          ],
        ),
        home: const Login(),
      ),
    );
  }
}
