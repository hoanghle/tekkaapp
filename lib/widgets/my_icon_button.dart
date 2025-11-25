import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/constants/ui_values.dart';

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
    final isSvg = iconUrl.toLowerCase().endsWith('.svg');

    return GestureDetector(
      onTap: onTap,
      child: isSvg
          ? SvgPicture.asset(
        iconUrl,
        width: size,
        height: size,
        fit: BoxFit.contain,
        colorFilter: const ColorFilter.mode(
        AppColor.primaryColor,
        BlendMode.srcIn,
      ),
      )
          : Image.asset(
        iconUrl,
        width: size,
        height: size,
          fit: BoxFit.contain

      ),
    );
  }
}
