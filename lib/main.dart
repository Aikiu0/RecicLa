import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'core/core_theme.dart';
import 'recicla_provider.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    ChangeNotifierProvider(
      create: (context) => ReciclaProvider(),
      child: const ReciclaApp(),
    ),
  );
}

class ReciclaApp extends StatelessWidget {
  const ReciclaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RecicLa',
      debugShowCheckedModeBanner: false,
      theme: buildReciclaTheme(),
      home: const SplashScreen(),
    );
  }
}