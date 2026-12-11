import 'package:flutter/material.dart';

import 'screen/signin_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Feedback',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF236B52)),
        scaffoldBackgroundColor: const Color(0xFFF7F8F4),
      ),
      home: const SignInScreen(),
    );
  }
}
