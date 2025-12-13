import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/main/order/bloc/checkout_bloc.dart';
import 'package:tekka_flutter_project/models/voucher/voucher.dart';

import '../../../../core/constants/strings.dart';

class VoucherSection extends StatelessWidget {
  final Voucher? selectedVoucher;
  final double orderTotal;
  final List<int> productIds;

  const VoucherSection({
    super.key,
    this.selectedVoucher,
    required this.orderTotal,
    required this.productIds,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
      Text(
        'KHUYẾN MÃI',
        style: AppTextStyle.headerStyle.copyWith(
          color: AppColor.blackColor,
          fontSize: 18,
        ),
      ),
      const SizedBox(height: 12),

      Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColor.whiteColor,
            borderRadius: AppBoxDecoration.cardBorderRadius,
            border: Border.all(color: AppColor.greyBorderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () async {
                  final result = await context.pushNamed(
                  'select-voucher-page',
                    extra: {
                      'selectedVoucher': selectedVoucher,
                      'orderTotal': orderTotal,
                      'productIds': productIds
                    },
                  );
                  if (result != null && result is Voucher) {
                    context.read<CheckoutBloc>().add(
                          CheckoutEvent.selectVoucher(voucher: result),
                        );
                  } else if (result == null) {
                    context.read<CheckoutBloc>().add(
                          const CheckoutEvent.selectVoucher(voucher: null),
                        );
                  }
                },
                child: Row(
                  children: [
                    const Icon(
                      Icons.discount_outlined,
                      color: AppColor.orangeColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        selectedVoucher != null
                            ? selectedVoucher!.name
                            : 'Chọn hoặc nhập mã khuyến mãi',
                        style: AppTextStyle.contentStyle,
                      ),
                    ),
                    SvgPicture.asset(
                      AppString.chevronRight,
                      width: 24,
                      height: 24,
                      colorFilter: const ColorFilter.mode(
                        AppColor.primaryColor,
                        BlendMode.srcIn,
                      ),
                    )
                  ],
                ),
              ),
            ],
          )
      )
    ]
    );
  }
}
