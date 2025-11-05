import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/constants/ui_values.dart';

class HeaderActionButtons extends StatelessWidget {
  final VoidCallback? onBack;
  final VoidCallback? onCart;
  final VoidCallback? onNotification;
  final bool showBack;
  final bool showCart;
  final bool showNotification;

  const HeaderActionButtons({
    super.key,
    this.onBack,
    this.onCart,
    this.onNotification,
    this.showBack = true,
    this.showCart = true,
    this.showNotification = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (showBack)
            _CircleGlassButton(
              icon: Icons.arrow_back_outlined,
              onTap: onBack ?? () => Navigator.of(context).pop(),
            ),
          Row(
            children: [
              if (showCart)
                _CircleGlassButton(
                  icon: Icons.shopping_cart_outlined,
                  onTap: onCart,
                ),
              if (showNotification) ...[
                const SizedBox(width: 10),
                _CircleGlassButton(
                  icon: Icons.notifications_none_outlined,
                  onTap: onNotification,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _CircleGlassButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _CircleGlassButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(50),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.25),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 0.8,
              ),
            ),
            padding: const EdgeInsets.all(8),
            child: Icon(
              icon,
              color: AppColor.primaryColor,
              size: 28,
            ),
          ),
        ),
      ),
    );
  }
}
