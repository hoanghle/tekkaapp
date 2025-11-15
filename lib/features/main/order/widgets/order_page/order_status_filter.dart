import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/main/order/bloc/order_bloc.dart';

class OrderStatusFilter extends StatelessWidget {
  const OrderStatusFilter({super.key});

  @override
  Widget build(BuildContext context) {
    final statuses = [
      {'value': 'all', 'label': 'Tất cả'},
      {'value': 'pending', 'label': 'Chờ xử lý'},
      {'value': 'confirmed', 'label': 'Đã xác nhận'},
      {'value': 'shipping,delivered', 'label': 'Đang giao'},
      {'value': 'completed', 'label': 'Đã giao'},
      {'value': 'cancelled', 'label': 'Đã hủy'},
    ];
    
    return BlocBuilder<OrderBloc, OrderState>(
      builder: (context, state) {
        String selectedStatus = 'all';

        if (state is Loaded) {
          selectedStatus = state.selectedStatus;
        }

        return SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: statuses.length,
            separatorBuilder: (context, index) => const SizedBox(width: 24),
            itemBuilder: (context, index) {
              final status = statuses[index];
              final isSelected = selectedStatus == status['value'];
              return GestureDetector(
                onTap: () {
                  context.read<OrderBloc>().add(
                    OrderEvent.filterByStatus(status: status['value']!),
                  );
                },
                child: IntrinsicWidth(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        status['label']!,
                        style: AppTextStyle.contentStyle.copyWith(
                          fontSize: AppValue.defaultFontSize,
                          color: isSelected ? AppColor.primaryColor : AppColor.blackColor,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        height: 2,
                        width: double.infinity,
                        color: isSelected ? AppColor.primaryColor : Colors.transparent,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
