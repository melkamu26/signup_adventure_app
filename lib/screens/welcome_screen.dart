import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import 'signup_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.surface,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutBack,
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: cs.primary,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: cs.primary.withOpacity(.25), blurRadius: 18)],
                ),
                child: const Icon(Icons.emoji_emotions, color: Colors.white, size: 60),
              ),
              const SizedBox(height: 28),
              AnimatedTextKit(
                totalRepeatCount: 1,
                animatedTexts: [
                  TypewriterAnimatedText(
                    'Join The Adventure!',
                    textStyle: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold),
                    speed: const Duration(milliseconds: 80),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Create your account and start your journey.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              FilledButton.icon(
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Start Adventure'),
                onPressed: () {
                  Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const SignupScreen()));
                },
                style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}