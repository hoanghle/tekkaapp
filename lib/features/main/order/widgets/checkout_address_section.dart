import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/main/order/bloc/checkout_bloc.dart';
import 'package:tekka_flutter_project/models/address/user_address_model.dart';

import '../../../../core/constants/strings.dart';

class CheckoutAddressSection extends StatelessWidget {
  final List<UserAddress> addresses;
  final UserAddress? selectedAddress;

  const CheckoutAddressSection({
    super.key,
    required this.addresses,
    this.selectedAddress,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'THÔNG TIN CÁ NHÂN',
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
            border: Border.all(color: AppColor.primaryColor, width: 1),
          ),
          child: InkWell(
            onTap: addresses.isNotEmpty
                ? () async {
                    final result = await context.pushNamed(
                      'select-address-page',
                      extra: {
                        'addresses': addresses,
                        'selectedAddress': selectedAddress,
                      },
                    );
                    if (result != null && result is UserAddress) {
                      context.read<CheckoutBloc>().add(
                            CheckoutEvent.selectAddress(address: result),
                          );
                    }
                  }
                : null,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (selectedAddress != null && selectedAddress!.id != 0)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  selectedAddress!.receiverName,
                                  style: AppTextStyle.contentStyle.copyWith(
                                    fontSize: AppValue.defaultFontSize,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '(${selectedAddress!.receiverPhone})',
                                  style: AppTextStyle.contentStyle.copyWith(
                                    fontWeight: FontWeight.w400,
                                    color: AppColor.greyIconColor,
                                    fontSize: AppValue.defaultFontSize,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              selectedAddress!.receiverAddress,
                              style: AppTextStyle.contentStyle.copyWith(
                                fontSize: AppValue.defaultFontSize,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${selectedAddress!.wardName}, ${selectedAddress!.districtName}, ${selectedAddress!.provinceName}',
                              style: AppTextStyle.contentStyle.copyWith(
                                fontSize: AppValue.defaultFontSize,
                              ),
                            ),
                          ],
                        )
                      else
                        Text(
                          'Chưa có địa chỉ giao hàng',
                          style: AppTextStyle.contentStyle.copyWith(
                            color: AppColor.greyIconColor,
                          ),
                        ),
                    ],
                  ),
                ),
                if (addresses.isNotEmpty) ...[
                  const SizedBox(width: 8),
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
              ],
            ),
          ),
        ),
      ],
    );
  }
}
