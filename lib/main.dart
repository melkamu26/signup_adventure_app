import 'package:flutter/material.dart';
import 'screens/welcome_screen.dart';

void main() => runApp(const SignupAdventureApp());

class SignupAdventureApp extends StatelessWidget {
  const SignupAdventureApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Signup Adventure',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.deepPurple,
        useMaterial3: true,
      ),
      home: const WelcomeScreen(),
    );
  }
}