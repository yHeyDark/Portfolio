import 'package:flutter/material.dart';

import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

/// Primeira tela: pede só o nome. Salvo no aparelho.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = TextEditingController();

  bool get _valid => _controller.text.trim().isNotEmpty;

  void _submit() {
    if (!_valid) return;
    AtrioScope.read(context).setName(_controller.text);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AccentCard(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Átrio',
                        style: heading(18)),
                    const SizedBox(height: 40),
                    Text('Guarde o que importa', style: heading(34)),
                    Text('onde você já mora.',
                        style: heading(34, weight: FontWeight.w300)),
                    const SizedBox(height: 14),
                    const Text(
                      'Transforme cômodos e caminhos que você conhece em um palácio da memória.',
                      style: TextStyle(fontSize: 15, height: 1.4),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              const Text('Como podemos te chamar?',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextField(
                controller: _controller,
                maxLength: 40,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                style: const TextStyle(fontSize: 17),
                decoration: const InputDecoration(
                  hintText: 'Seu nome',
                  counterText: '',
                ),
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 8),
              const Text(
                'Seus dados ficam só neste aparelho.',
                style: TextStyle(fontSize: 13, color: AC.muted),
              ),
              const SizedBox(height: 28),
              FilledButton(
                onPressed: _valid ? _submit : null,
                child: const Text('Começar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
