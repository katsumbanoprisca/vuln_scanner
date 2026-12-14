import 'package:flutter/material.dart';

Color severityColor(String s) {
  switch (s) {
    case 'critical':
      return const Color(0xFFB71C1C);
    case 'high':
      return const Color(0xFFE65100);
    case 'medium':
      return const Color(0xFFF9A825);
    default:
      return const Color(0xFF558B2F);
  }
}

String severityLabel(String s) {
  switch (s) {
    case 'critical':
      return 'CRITIQUE';
    case 'high':
      return 'ELEVEE';
    case 'medium':
      return 'MOYENNE';
    default:
      return 'FAIBLE';
  }
}

class SeverityChip extends StatelessWidget {
  const SeverityChip(this.severity, {super.key});
  final String severity;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: severityColor(severity),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        severityLabel(severity),
        style: const TextStyle(
            color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }
}
