import 'package:flutter/material.dart';
import '../widgets/custom_button.dart';

class QuickReply extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const QuickReply({
    super.key,
    required this.text,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return CustomButton(
      text: text,
      backgroundColor: const Color(0xFFF3F4F6),
      textColor: const Color(0xFF4B5563),
      onPressed: onPressed,
    );
  }
}
