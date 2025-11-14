import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

class OrderStatusTimeline extends StatelessWidget {
  final String status;

  const OrderStatusTimeline({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final statuses = [
      {'key': 'pending', 'label': 'Chờ xử lý'},
      {'key': 'confirmed', 'label': 'Đã xác \nnhận'},
      {'key': 'shipping', 'label': 'Đang giao hàng'},
      {'key': 'delivered', 'label': 'Đã hoàn thành'},
    ];

    int currentIndex = statuses.indexWhere((s) => s['key'] == status);
    if (currentIndex == -1) currentIndex = 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'TRẠNG THÁI',
          style: AppTextStyle.headerStyle.copyWith(
            fontSize: 18,
            color: AppColor.blackColor,
          ),
        ),
        const SizedBox(height: 16),

        Padding(
          padding: AppPadding.pageHorizontalPadding,
          child: LayoutBuilder(
            builder: (context, constraints) {
              const double outerDotSize = 34;
              const double innerDotSize = 22;

              final double itemWidth =
                  constraints.maxWidth / statuses.length;

              final int totalSegments = statuses.length - 1;
              final double progress =
              totalSegments == 0 ? 0 : currentIndex / totalSegments;

              return Column(
                children: [
                  SizedBox(
                    height: 40,
                    child: Stack(
                      alignment: Alignment.topLeft,
                      children: [
                        Positioned(
                          top: outerDotSize / 2,
                          left: itemWidth / 2,
                          right: itemWidth / 2,
                          child: Container(
                            height: 2,
                            color: AppColor.greyBorderColor,
                          ),
                        ),
                        if (progress > 0)
                          Positioned(
                            top: outerDotSize / 2,
                            left: itemWidth / 2,
                            width:
                            (constraints.maxWidth - itemWidth) * progress,
                            child: Container(
                              height: 2,
                              color: AppColor.primaryColor,
                            ),
                          ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children:
                          List.generate(statuses.length, (index) {
                            final isActive = index <= currentIndex;

                            return SizedBox(
                              width: itemWidth,
                              child: Center(
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Container(
                                      width: outerDotSize,
                                      height: outerDotSize,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isActive
                                            ? AppColor.primaryColor
                                            .withOpacity(0.2)
                                            : AppColor.greyBorderColor
                                            .withOpacity(0.2),
                                      ),
                                    ),
                                    Container(
                                      width: innerDotSize,
                                      height: innerDotSize,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isActive
                                            ? AppColor.primaryColor
                                            : AppColor.greyBorderColor,
                                      ),
                                    ),
                                    if (isActive)
                                      const Icon(
                                        Icons.check,
                                        color: Colors.white,
                                        size: innerDotSize * 0.7,
                                      ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: List.generate(statuses.length, (index) {
                      final isActive = index <= currentIndex;

                      return SizedBox(
                        width: itemWidth,
                        child: Text(
                          statuses[index]['label']!,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          softWrap: true,
                          style: AppTextStyle.contentStyle.copyWith(
                            fontSize: AppValue.smallFontSize,
                            color: isActive
                                ? AppColor.primaryColor
                                : AppColor.greyIconColor,
                            fontWeight: isActive
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
