import 'package:flutter/material.dart';

class MyIconButton extends StatelessWidget {
  final String iconUrl;
  final VoidCallback? onTap;
  final double size;
  const MyIconButton({
    super.key,
    required this.iconUrl,
    this.onTap,
    this.size = 24,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Image.asset(
        iconUrl,
        width: size,
        height: size,
      ),
    );
  }
}
