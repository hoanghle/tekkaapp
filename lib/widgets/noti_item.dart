import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/models/noti/notification.dart';
import 'package:tekka_flutter_project/widgets/my_icon_button.dart';

class NotiItem extends StatelessWidget {
  final String title;
  final String content;
  final NotificationData? data;
  final bool isRead;
  final VoidCallback? onTap;
  final bool isGlobalNoti;
  final DateTime? createdAt;
  final bool isAdminSystemNoti;
  final bool isActive;
  final VoidCallback? onLockTap;
  const NotiItem({
    super.key,
    required this.title,
    required this.content,
    this.isRead = false,
    this.isGlobalNoti = true,
    this.onTap,
    this.data,
    this.createdAt,
    this.isAdminSystemNoti = false,
    this.isActive = true,
    this.onLockTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16.0),
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: AppBoxDecoration.cardBorderRadius,
          color: isRead
              ? AppColor.whiteColor
              : AppColor.primaryColor.withOpacity(0.1),
          border: Border.all(
              color: isRead ? AppColor.greyBorderColor : AppColor.primaryColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isAdminSystemNoti)
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isActive
                          ? AppColor.primaryColor.withOpacity(0.1)
                          : Colors.grey.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isActive ? Colors.green : Colors.grey,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isActive ? "Đang hoạt động" : "Vô hiệu hóa",
                          style: AppTextStyle.lableStyle.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isActive
                                ? AppColor.blackColor
                                : AppColor.greyContentColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  MyIconButton(
                    iconUrl:
                        isActive ? AppString.lockOpenIcon : AppString.lockIcon,
                    size: 20,
                    onTap: onLockTap,
                  ),
                ],
              ),
            if (isAdminSystemNoti) const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyle.lableStyle.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            (data != null)
                ? RichText(
                    text: TextSpan(
                      style: AppTextStyle.contentStyle,
                      children: highlightOrderCode(
                        content,
                        data?.orderCode ?? "",
                        AppTextStyle.contentStyle,
                        AppTextStyle.contentStyle.copyWith(
                          color: AppColor.primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  )
                : Text(content, style: AppTextStyle.contentStyle),
            const SizedBox(height: 4),
            createdAt != null
                ? Text(
                    "Ngày tạo: ${DateFormat('dd/MM/yyyy HH:mm').format(createdAt!)}",
                    style: AppTextStyle.contentStyle.copyWith(
                      fontSize: 12,
                      color: AppColor.greyContentColor,
                    ),
                  )
                : const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }

  List<TextSpan> highlightOrderCode(
    String message,
    String orderCode,
    TextStyle normalStyle,
    TextStyle highlightStyle,
  ) {
    final code = "#$orderCode";
    final parts = message.split(code);

    List<TextSpan> spans = [];

    for (var i = 0; i < parts.length; i++) {
      spans.add(TextSpan(text: parts[i], style: normalStyle));

      if (i < parts.length - 1) {
        spans.add(
          TextSpan(text: code, style: highlightStyle),
        );
      }
    }

    return spans;
  }
}
