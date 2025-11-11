import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

class Specifications extends StatefulWidget {
  final Map<String, String> specs;

  const Specifications({
    super.key,
    required this.specs,
  });

  @override
  State<Specifications> createState() => _SpecificationsState();
}

class _SpecificationsState extends State<Specifications> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final entries = widget.specs.entries.toList();

    // Nếu chưa bấm "xem thêm", chỉ lấy 3-4 thông số đầu
    final visibleEntries = _showAll
        ? entries
        : entries.take(4).toList(); // chỉnh số lượng tuỳ thích (3 hoặc 4)

    return Container(
      width: double.infinity,
      color: AppColor.whiteColor,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Thông số kỹ thuật",
              style: AppTextStyle.lableStyle.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 8),

            // danh sách thông số
            Column(
              children: List.generate(visibleEntries.length, (index) {
                final entry = visibleEntries[index];
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Text(
                              "${entry.key}:",
                              style: AppTextStyle.contentStyle.copyWith(
                                color: AppColor.blackColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 3,
                            child: Text(
                              entry.value,
                              textAlign: TextAlign.left,
                              style: AppTextStyle.contentStyle.copyWith(
                                color: AppColor.blackColor.withOpacity(0.9),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (index != visibleEntries.length - 1)
                      Divider(
                        color: AppColor.greyBorderColor.withOpacity(0.3),
                        height: 1,
                        thickness: 1,
                      ),
                  ],
                );
              }),
            ),

            // nút xem thêm / thu gọn
            if (entries.length > 4)
              Center(
                child: TextButton(
                  onPressed: () {
                    setState(() {
                      _showAll = !_showAll;
                    });
                  },
                  child: Column(
                    children: [
                      Text(
                        _showAll ? "Thu gọn" : "Xem thêm",
                        style: AppTextStyle.contentStyle.copyWith(
                          color: AppColor.primaryColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Icon(
                        _showAll ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                        color: AppColor.primaryColor,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
