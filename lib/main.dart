import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'src/theme/app_theme.dart';
import 'src/ui/screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await runConfig();
  runApp(const ProviderScope(child: SnakeBiteApp()));
}

Future<void> runConfig() async {
  // Placeholder: initialize AdMob, secure storage, analytics
  // await GoogleMobileAds.instance.initialize();
}

class SnakeBiteApp extends ConsumerWidget {
  const SnakeBiteApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'SnakeBite',
      debugShowCheckedModeBanner: false,
      theme: SnakeBiteTheme.light,
      darkTheme: SnakeBiteTheme.dark,
      themeMode: ThemeMode.system,
      home: const HomeScreen(),
    );
  }
}
