import 'package:flutter/material.dart';
import '../core/constants/ui_values.dart';

Future<String?> showInputDialog({
  required BuildContext context,
  String title = 'NHẬP GIÁ TRỊ',
  String? hint,
  String? label,
  String cancelText = 'Hủy',
  String confirmText = 'Thêm',
  Color confirmColor = AppColor.primaryColor,
  Color cancelColor = AppColor.primaryColor,
  bool barrierDismissible = true,
}) async {
  final textController = TextEditingController();
  
  final result = await showDialog<String>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (ctx) {
      return Dialog(
        backgroundColor: AppColor.whiteColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: confirmColor,
            width: 0.8,
          ),
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: 40),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: AppTextStyle.montStyle.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: confirmColor,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: textController,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: label ?? 'Giá trị',
                  hintText: hint,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: confirmColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: confirmColor, width: 2),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                onSubmitted: (value) {
                  if (value.trim().isNotEmpty) {
                    Navigator.pop(ctx, value.trim());
                  }
                },
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: cancelColor,
                          width: 0.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: Colors.white,
                      ),
                      child: Text(
                        cancelText,
                        style: AppTextStyle.montStyle.copyWith(
                          color: cancelColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        final value = textController.text.trim();
                        if (value.isNotEmpty) {
                          Navigator.pop(ctx, value);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: confirmColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text(
                        confirmText,
                        style: AppTextStyle.montStyle.copyWith(
                          color: AppColor.whiteColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );

  return result;
}
