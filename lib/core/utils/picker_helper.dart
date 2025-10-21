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
  final controller = ScrollController();

  if (initialValue != null) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final index = items.indexOf(initialValue);
      if (index >= 0 && controller.hasClients) {
        controller.jumpTo(index * 56.0);
      }
    });
  }

  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            Flexible(
              child: ListView.builder(
                controller: controller,
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  final label = labelBuilder(item);
                  final isSelected = item == initialValue;

                  return ListTile(
                    selected: isSelected,
                    selectedColor: Colors.blue,
                    title: _buildHighlightedText(label, keyword),
                    onTap: () => Navigator.pop(context, item),
                  );
                },
              ),
            ),
          ],
        ),
      );
    },
  );
}

Widget _buildHighlightedText(String text, String? keyword) {
  if (keyword == null || keyword.isEmpty) {
    return Text(text);
  }

  final lowerText = text.toLowerCase();
  final lowerKeyword = keyword.toLowerCase();
  final startIndex = lowerText.indexOf(lowerKeyword);

  if (startIndex == -1) {
    return Text(text);
  }

  final endIndex = startIndex + keyword.length;
  return RichText(
    text: TextSpan(
      style: const TextStyle(color: Colors.black),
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
