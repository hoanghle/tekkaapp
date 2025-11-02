import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/constants/ui_values.dart';

class Description extends StatefulWidget{
  final String description;
  const Description({Key? key, required this.description}) : super(key: key);

  @override
  State<Description> createState() => _DescriptionState();
}

class _DescriptionState extends State<Description> {
  bool _isExpanded = false;
  static const int _maxLinesCollapsed = 5;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColor.whiteColor,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mô tả sản phẩm',
              style: AppTextStyle.lableStyle.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedCrossFade(
              firstChild: Text(
                widget.description,
                style: AppTextStyle.contentStyle.copyWith(
                  color: AppColor.blackColor.withOpacity(0.7),
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: _maxLinesCollapsed,
              ),
              secondChild: Text(
                widget.description,
                style: AppTextStyle.contentStyle.copyWith(
                  color: AppColor.blackColor.withOpacity(0.7),
                ),
              ),
              crossFadeState: _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 200),
            ),
            const SizedBox(height: 4),
            Center(
              child: GestureDetector(
                onTap: () {
                  setState(() => _isExpanded = !_isExpanded);
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      _isExpanded ? "Thu gọn" : "Xem thêm",
                      style: AppTextStyle.contentStyle.copyWith(
                        color: AppColor.primaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Icon(
                      _isExpanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      size: 20,
                      color: AppColor.primaryColor,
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