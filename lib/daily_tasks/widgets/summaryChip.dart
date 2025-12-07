import 'package:flutter/material.dart';

class SummaryChip extends StatelessWidget {
  const SummaryChip({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Chip(
      backgroundColor: Colors.white.withOpacity(.2),
      label: Text('$label · $value', style: const TextStyle(color: Colors.black)),
    );
  }
}