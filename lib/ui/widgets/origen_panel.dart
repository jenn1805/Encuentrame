import 'package:flutter/material.dart';

class OrigenPanel extends StatelessWidget {
  const OrigenPanel({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF16243A),
        border: Border.all(color: const Color(0xFF41D6C3).withOpacity(0.3)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: child,
    );
  }
}
