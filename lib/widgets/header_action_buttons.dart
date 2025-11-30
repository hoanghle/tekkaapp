import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../core/constants/ui_values.dart';
import '../core/constants/strings.dart';

class HeaderActionButtons extends StatelessWidget {
  final VoidCallback? onBack;
  final VoidCallback? onCart;
  final VoidCallback? onNotification;
  final VoidCallback? onEditCart;
  final bool showBack;
  final bool showCart;
  final bool showNotification;
  final bool showEditCart;
  final String editText;
  final int cartLength;

  const HeaderActionButtons({
    super.key,
    this.onBack,
    this.onCart,
    this.onNotification,
    this.onEditCart,
    this.showBack = true,
    this.showCart = true,
    this.showNotification = false,
    this.showEditCart = false,
    this.editText = "Sửa",
    this.cartLength = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (showBack)
            _CircleGlassButton(
              svgAsset: AppString.chevronLeft,
              onTap: onBack ?? () => Navigator.of(context).pop(),
            ),
          Row(
            children: [
              if (showEditCart)
                TextButton(
                  onPressed: onEditCart,
                  child: Text(
                    editText,
                    style: AppTextStyle.montStyle.copyWith(
                      color: AppColor.primaryColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
              if (showCart)
                ClipRRect(
                  borderRadius: BorderRadius.circular(50),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                    child: GestureDetector(
                      onTap: onCart,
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
                        child: Stack(
                          children: [
                            Image.asset(
                              AppString.cart,
                              color: AppColor.primaryColor,
                              width: 28,
                              height: 28,
                            ),
                            Positioned(
                              top: 0,
                              right: 0,
                              child: Container(
                                height: 13,
                                width: 13,
                                decoration: const BoxDecoration(
                                  color: AppColor.alertColor,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    cartLength.toString(),
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: AppColor.whiteColor,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              if (showNotification) ...[
                const SizedBox(width: 10),
                _CircleGlassButton(
                  svgAsset: AppString.notiIcon,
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
  final String? svgAsset;
  final String? iconUrl;
  final VoidCallback? onTap;

  const _CircleGlassButton({
    this.svgAsset,
    this.iconUrl,
    this.onTap,
  });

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
            child: svgAsset != null
                ? SizedBox(
                    width: 28,
                    height: 28,
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: SvgPicture.asset(
                        svgAsset!,
                        colorFilter: const ColorFilter.mode(
                          AppColor.primaryColor,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  )
                : Image.asset(
                    iconUrl ?? "",
                    color: AppColor.primaryColor,
                    width: 28,
                    height: 28,
                  ),
          ),
        ),
      ),
    );
  }
}
