import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/models/noti/notification.dart';

class NotiItem extends StatelessWidget {
  final String title;
  final String content;
  final NotificationData? data;
  final bool isRead;
  final VoidCallback? onTap;
  final bool isGlobalNoti;
  final DateTime? createdAt;
  final bool isAdminSystemNoti;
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
            Text(
              title,
              style: AppTextStyle.lableStyle.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            (!isGlobalNoti && data != null)
                ? RichText(
                    text: TextSpan(
                      style: AppTextStyle.contentStyle,
                      children: highlightOrderCode(
                        content,
                        data!.orderCode,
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
