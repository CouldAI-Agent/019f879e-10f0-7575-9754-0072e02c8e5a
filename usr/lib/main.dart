import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'presentation_provider.dart';
import 'editor_screen.dart';
import 'presentation_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => PresentationProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PowerPoint Clone',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const EditorScreen(),
        '/present': (context) => const PresentationScreen(),
      },
    );
  }
}
