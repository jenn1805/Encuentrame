import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../ui/widgets/origen_panel.dart';

class UmbralScreen extends StatelessWidget {
  const UmbralScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              Text('Origen', style: Theme.of(context).textTheme.displayMedium),
              const SizedBox(height: 16),
              const OrigenPanel(
                child: Text(
                  'Despiertas en El Umbral. Una brújula apagada late entre tus manos, como si esperara una primera decisión.',
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => context.go('/map'),
                child: const Text('Entrar a Asteria'),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
