import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'widgets/gradient_background.dart';

void main() => runApp(const DoDayApp());

class DoDayApp extends StatelessWidget {
  const DoDayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Do Day',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      builder: (context, child) => GradientBackground(child: child!),
      home: const Scaffold(body: Center(child: Text('Do Day'))),
    );
  }
}
