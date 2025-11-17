import 'package:flutter/material.dart';

class AdditionalCard extends StatelessWidget {
  final IconData icons;
  final String label;
  final String value;
  const AdditionalCard({
    super.key,
    required this.icons,
    required this.label,
    required this.value
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(
          icons,
          size: 32,
        ),
        const SizedBox(height: 10),
        Text(label),
        const SizedBox(height: 10),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        )
      ],
    );
  }
}
