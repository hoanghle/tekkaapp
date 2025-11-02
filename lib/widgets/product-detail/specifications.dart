import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

class Specifications extends StatelessWidget {
  final Map<String, String> specs;

  const Specifications({
    super.key,
    required this.specs,
  });

  @override
  Widget build(BuildContext context) {
    final entries = specs.entries.toList();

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
            Column(
              children: List.generate(entries.length, (index) {
                final entry = entries[index];
                return Column(
                  children: [
                    Padding(
                      padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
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
                    if (index != entries.length - 1)
                      Divider(
                        color: AppColor.greyBorderColor.withOpacity(0.3),
                        height: 1,
                        thickness: 1,
                      ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
