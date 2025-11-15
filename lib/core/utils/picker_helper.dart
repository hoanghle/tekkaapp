import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

Future<T?> showPicker<T>({
  required BuildContext context,
  required List<T> items,
  required String Function(T) labelBuilder,
  String? title,
  T? initialValue,
  String? keyword,
}) async {
  int selectedIndex = initialValue != null ? items.indexOf(initialValue) : 0;

  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          final isLoading = items.isEmpty;

          return Container(
            height: MediaQuery.of(context).size.height * 0.3,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text("Hủy",
                              style: AppTextStyle.contentStyle),
                        ),
                        if (title != null)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12.0),
                            child: Text(
                              title,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        TextButton(
                          onPressed: isLoading
                              ? null
                              : () => Navigator.pop(
                                    context,
                                    items[selectedIndex],
                                  ),
                          child: Text(
                            "Lưu",
                            style: AppTextStyle.contentStyle.copyWith(
                              color: isLoading
                                  ? Colors.grey
                                  : AppColor.primaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppColor.primaryColor,
                              strokeWidth: 2.5,
                            ),
                          )
                        : CupertinoPicker(
                            scrollController: FixedExtentScrollController(
                              initialItem: selectedIndex,
                            ),
                            itemExtent: 48.0,
                            useMagnifier: true,
                            magnification: 1.1,
                            onSelectedItemChanged: (index) {
                              setState(() => selectedIndex = index);
                            },
                            children:
                                List.generate(items.length, (index) {
                              final item = items[index];
                              final label = labelBuilder(item);
                              final isSelected = index == selectedIndex;

                              return Center(
                                child: DefaultTextStyle(
                                  style: TextStyle(
                                    fontSize: isSelected ? 17 : 15,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? AppColor.primaryColor
                                        : Colors.black87,
                                    fontFamily: AppTextStyle.montFont,
                                  ),
                                  child: _buildHighlightedText(label, keyword),
                                ),
                              );
                            }),
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

Widget _buildHighlightedText(String text, String? keyword) {
  if (keyword == null || keyword.isEmpty) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontFamily: AppTextStyle.montFont,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  final lowerText = text.toLowerCase();
  final lowerKeyword = keyword.toLowerCase();
  final startIndex = lowerText.indexOf(lowerKeyword);

  if (startIndex == -1) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontFamily: AppTextStyle.montFont,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  final endIndex = startIndex + keyword.length;
  return RichText(
    textAlign: TextAlign.center,
    text: TextSpan(
      style: const TextStyle(
        fontSize: 14,
        fontFamily: AppTextStyle.montFont,
        fontWeight: FontWeight.w500,
        color: Colors.black,
      ),
      children: [
        TextSpan(text: text.substring(0, startIndex)),
        TextSpan(
          text: text.substring(startIndex, endIndex),
          style: const TextStyle(
            color: AppColor.primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        TextSpan(text: text.substring(endIndex)),
      ],
    ),
  );
}
