import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/core/services/session_data.dart';
import 'package:tekka_flutter_project/features/main/order/bloc/order_bloc.dart';
import 'package:tekka_flutter_project/features/main/order/widgets/order_page/order_card.dart';
import 'package:tekka_flutter_project/features/main/order/widgets/order_page/order_status_filter.dart';
import 'package:tekka_flutter_project/models/role/user_role.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';

class OrderPage extends StatelessWidget {
  const OrderPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isAdmin = SessionData.mine?.role == UserRole.admin;

    return BlocProvider(
      create: (context) => OrderBloc()
        ..add(isAdmin
            ? const OrderEvent.getAllOrders()
            : OrderEvent.getOrdersByUser(userId: SessionData.mine?.id ?? 0)),
      child: Scaffold(
        backgroundColor: AppColor.whiteColor,
        appBar: const MyAppBar(
          isLeadingImplied: false,
        ),
        body: Padding(
          padding: AppPadding.pageHorizontalPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isAdmin ? "QUẢN LÝ ĐƠN HÀNG" : "ĐƠN HÀNG CỦA TÔI",
                style: AppTextStyle.headerStyle,
              ),
              const SizedBox(height: 16),
              const OrderStatusFilter(),
              const SizedBox(height: 16),
              Expanded(
                child: BlocConsumer<OrderBloc, OrderState>(
                  listener: (context, state) {
                    if (state is Error) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(state.message),
                          backgroundColor: AppColor.alertColor,
                        ),
                      );
                    }

                    if (state is Created) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Đặt hàng thành công!'),
                          backgroundColor: AppColor.tealColor,
                        ),
                      );

                      context.read<OrderBloc>().add(
                            isAdmin
                                ? const OrderEvent.getAllOrders()
                                : OrderEvent.getOrdersByUser(
                                    userId: SessionData.mine?.id ?? 0),
                          );
                    }

                    if (state is Cancelled) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Đã hủy đơn hàng thành công!'),
                          backgroundColor: AppColor.tealColor,
                        ),
                      );

                      context.read<OrderBloc>().add(
                            isAdmin
                                ? const OrderEvent.getAllOrders()
                                : OrderEvent.getOrdersByUser(
                                    userId: SessionData.mine?.id ?? 0),
                          );
                    }

                    if (state is StatusUpdated) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Cập nhật trạng thái thành công!'),
                          backgroundColor: AppColor.tealColor,
                        ),
                      );

                      context.read<OrderBloc>().add(
                            isAdmin
                                ? const OrderEvent.getAllOrders()
                                : OrderEvent.getOrdersByUser(
                                    userId: SessionData.mine?.id ?? 0),
                          );
                    }
                  },
                  builder: (context, state) {
                    if (state is Initial) {
                      return const Center(
                        child: Text('Chưa có đơn hàng nào'),
                      );
                    }

                    if (state is Loading) {
                      return const Center(
                        child: CircularProgressIndicator(color: AppColor.primaryColor),
                      );
                    }

                    if (state is Error) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline,
                                size: 64, color: AppColor.alertColor),
                            const SizedBox(height: 16),
                            Text(state.message),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () {
                                context.read<OrderBloc>().add(
                                      isAdmin
                                          ? const OrderEvent.getAllOrders()
                                          : OrderEvent.getOrdersByUser(
                                              userId:
                                                  SessionData.mine?.id ?? 0),
                                    );
                              },
                              child: const Text('Thử lại'),
                            ),
                          ],
                        ),
                      );
                    }

                    if (state is Created) {
                      return const Center(
                        child: CircularProgressIndicator(
                            color: AppColor.primaryColor),
                      );
                    }

                    if (state is Loaded) {
                      final orders = state.orders;
                      final filtered = state.filteredOrders;

                      if (filtered.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.shopping_bag_outlined,
                                size: 64,
                                color: AppColor.greyIconColor,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Chưa có đơn hàng nào',
                                style: AppTextStyle.contentStyle.copyWith(
                                  color: AppColor.greyIconColor,
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      return RefreshIndicator(
                        color: AppColor.primaryColor,
                        onRefresh: () async {
                          context.read<OrderBloc>().add(
                                isAdmin
                                    ? const OrderEvent.getAllOrders()
                                    : OrderEvent.getOrdersByUser(
                                        userId: SessionData.mine?.id ?? 0),
                              );
                        },
                        child: ListView.separated(
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (_, i) => OrderCard(
                            order: filtered[i],
                            isAdminView: isAdmin,
                          ),
                        ),
                      );
                    }
                    return const SizedBox();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
