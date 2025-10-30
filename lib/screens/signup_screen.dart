import 'dart:async';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'success_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  // controllers
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _dob = TextEditingController();

  bool _showPassword = false;
  String _avatar = '😊';

  // confetti
  late final ConfettiController _confetti = ConfettiController(duration: const Duration(seconds: 3));

  // progress %
  double get _progress {
    int done = 0;
    if (_name.text.trim().isNotEmpty) done++;
    if (_email.text.trim().isNotEmpty) done++;
    if (_dob.text.trim().isNotEmpty) done++;
    if (_password.text.length >= 6) done++;
    if (_avatar.isNotEmpty) done++;
    return done / 5;
  }

  // milestones text
  String get _milestone {
    final p = _progress;
    if (p >= 1.0) return 'Ready for adventure! 🎉';
    if (p >= .75) return 'Almost done! 🙌';
    if (p >= .50) return 'Halfway there! 🔥';
    if (p >= .25) return 'Great start! 💪';
    return 'Let’s begin!';
  }

  // password strength 0..1
  double get _pwdStrength {
    final s = _password.text;
    int score = 0;
    if (s.length >= 6) score++;
    if (RegExp(r'[A-Z]').hasMatch(s)) score++;
    if (RegExp(r'[0-9]').hasMatch(s)) score++;
    if (RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(s)) score++;
    return (score / 4);
  }

  Color _strengthColor(double v, ColorScheme cs) {
    if (v < .34) return Colors.red;
    if (v < .67) return Colors.amber;
    return cs.primary;
    }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null) {
      _dob.text = '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      setState(() {});
      HapticFeedback.lightImpact();
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    // show confetti OVER this screen for 3s, then go to welcome
    _confetti.play();
    HapticFeedback.heavyImpact();
    setState(() {}); // to show overlay
    await Future<void>.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    _confetti.stop();

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, a, b) => SuccessScreen(name: _name.text.trim(), avatar: _avatar),
        transitionsBuilder: (_, a, __, child) {
          final fade = CurvedAnimation(parent: a, curve: Curves.easeOut);
          final scale = Tween<double>(begin: .96, end: 1).animate(fade);
          return FadeTransition(
            opacity: fade,
            child: ScaleTransition(scale: scale, child: child),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _dob.dispose();
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(title: const Text('Create Your Account')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              onChanged: () => setState(() {}), // refresh progress/milestone
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // header tip
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cs.primaryContainer.withOpacity(.5),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.tips_and_updates, color: cs.primary),
                        const SizedBox(width: 10),
                        Expanded(child: Text('Complete your adventure profile!', style: TextStyle(color: cs.primary, fontWeight: FontWeight.w600))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // progress tracker
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: cs.surfaceVariant.withOpacity(.6),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_milestone, style: const TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: _progress.clamp(0, 1),
                            minHeight: 10,
                            backgroundColor: cs.surface,
                            valueColor: AlwaysStoppedAnimation(cs.primary),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // name
                  TextFormField(
                    controller: _name,
                    decoration: const InputDecoration(
                      labelText: 'Adventure Name',
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
                  ),
                  const SizedBox(height: 14),

                  // email
                  TextFormField(
                    controller: _email,
                    decoration: const InputDecoration(
                      labelText: 'Email Address',
                      prefixIcon: Icon(Icons.email),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Enter email';
                      if (!v.contains('@') || !v.contains('.')) return 'Invalid email';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  // dob
                  TextFormField(
                    controller: _dob,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'Date of Birth',
                      prefixIcon: Icon(Icons.calendar_today),
                    ),
                    onTap: _pickDate,
                    validator: (v) => (v == null || v.isEmpty) ? 'Choose date' : null,
                  ),
                  const SizedBox(height: 14),

                  // password + strength
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: _password,
                        obscureText: !_showPassword,
                        decoration: InputDecoration(
                          labelText: 'Secret Password',
                          prefixIcon: const Icon(Icons.lock),
                          suffixIcon: IconButton(
                            onPressed: () => setState(() => _showPassword = !_showPassword),
                            icon: Icon(_showPassword ? Icons.visibility : Icons.visibility_off),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Enter password';
                          if (v.length < 6) return 'At least 6 chars';
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: _pwdStrength.clamp(0, 1),
                                minHeight: 8,
                                valueColor: AlwaysStoppedAnimation(
                                  _strengthColor(_pwdStrength, cs),
                                ),
                                backgroundColor: cs.surfaceVariant,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _pwdStrength < .34
                                ? 'Weak'
                                : _pwdStrength < .67
                                    ? 'Okay'
                                    : 'Strong',
                            style: TextStyle(
                                color: _strengthColor(_pwdStrength, cs),
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // avatar picker (emojis)
                  Text('Pick an avatar', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: ['👤', '👨‍🍳', '🦁', '🎮', '👨‍💻'] 
                        .map((e) => ChoiceChip(
                              label: Text(e, style: const TextStyle(fontSize: 22)),
                              selected: _avatar == e,
                              onSelected: (_) {
                                setState(() => _avatar = e);
                                HapticFeedback.selectionClick();
                              },
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 22),

                  // submit
                  FilledButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.celebration),
                    label: const Text('Sign Up'),
                    style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                  ),

                  const SizedBox(height: 16),
                  // playful helper
                  Center(
                    child: AnimatedTextKit(
                      totalRepeatCount: 1,
                      animatedTexts: [
                        TypewriterAnimatedText(
                          'Tip: Strong pass = Aa1! vibes ✨',
                          speed: const Duration(milliseconds: 40),
                          textStyle: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // confetti overlay (center blast)
        IgnorePointer(
          ignoring: true,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
              emissionFrequency: 0.06,
              numberOfParticles: 25,
              maxBlastForce: 30,
              minBlastForce: 10,
              gravity: 0.6,
            ),
          ),
        ),
      ],
    );
  }
}