import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

class OrderStatusTimeline extends StatelessWidget {
  final String status;
  final String? cancelReason;
  final DateTime? cancelledAt;

  const OrderStatusTimeline({
    super.key,
    required this.status,
    this.cancelReason,
    this.cancelledAt,
  });

  @override
  Widget build(BuildContext context) {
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
        
        // Nếu đơn hàng bị hủy, hiển thị UI khác
        if (status == 'cancelled')
          _buildCancelledStatus()
        else
          _buildNormalTimeline(),
      ],
    );
  }

  Widget _buildCancelledStatus() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColor.alertColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColor.alertColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColor.alertColor,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ĐƠN HÀNG ĐÃ BỊ HỦY',
                      style: AppTextStyle.titleStyle.copyWith(
                        color: AppColor.alertColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (cancelledAt != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Thời gian: ${DateFormat('dd/MM/yyyy HH:mm').format(cancelledAt!.toLocal())}',
                        style: AppTextStyle.contentStyle.copyWith(
                          fontSize: 13,
                          color: AppColor.greyIconColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (cancelReason != null && cancelReason!.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Text(
              'Lý do hủy:',
              style: AppTextStyle.titleStyle.copyWith(
                fontSize: 14,
                color: AppColor.blackColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              cancelReason!,
              style: AppTextStyle.contentStyle.copyWith(
                fontSize: 14,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNormalTimeline() {
    final statuses = [
      {'key': 'pending', 'label': 'Chờ xử lý'},
      {'key': 'confirmed', 'label': 'Đã xác \nnhận'},
      {'key': 'shipping', 'label': 'Đang giao'},
      {'key': 'delivered', 'label': 'ĐVVC đã giao'},
      {'key': 'completed', 'label': 'Hoàn thành'},
    ];

    int currentIndex = statuses.indexWhere((s) => s['key'] == status);
    if (currentIndex == -1) currentIndex = 0;

    return Padding(
      padding: AppPadding.pageHorizontalPadding,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const double outerDotSize = 34;
          const double innerDotSize = 22;

          final double itemWidth = constraints.maxWidth / statuses.length;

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
                        width: (constraints.maxWidth - itemWidth) * progress,
                        child: Container(
                          height: 2,
                          color: AppColor.primaryColor,
                        ),
                      ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(statuses.length, (index) {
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
                                        ? AppColor.primaryColor.withOpacity(0.2)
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
                        fontWeight:
                            isActive ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }
}
