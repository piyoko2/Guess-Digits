import 'package:flutter/material.dart';
import 'widgets/game_screen.dart';
import 'package:window_manager/window_manager.dart';

void main() async {

WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();

  const windowOptions = WindowOptions(
    size: Size(900, 600),
    center: true,
    title: 'Guess Digits',  // ← this is the title bar text
    minimumSize: Size(700, 500),
  );

  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Guess Digits',
       home: const GameScreen(),
      
    );
  }
}

