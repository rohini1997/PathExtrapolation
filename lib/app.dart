import 'package:flutter/material.dart';
import 'presentation/screens/path_extrapolation_screen.dart';

class PathExtrapolationApp extends StatelessWidget {
  const PathExtrapolationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Path Extrapolation',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const PathExtrapolationScreen(),
    );
  }
}