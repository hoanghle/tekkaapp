import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/models/address/user_address_model.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';
import 'package:tekka_flutter_project/widgets/my_user_address_item.dart';

class SelectAddressPage extends StatelessWidget {
  final List<UserAddress> addresses;
  final UserAddress? selectedAddress;

  const SelectAddressPage({
    super.key,
    required this.addresses,
    this.selectedAddress,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: const MyAppBar(),
      body: addresses.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.location_off_outlined,
                    size: 64,
                    color: AppColor.greyIconColor,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Chưa có địa chỉ nào',
                    style: AppTextStyle.contentStyle.copyWith(
                      color: AppColor.greyIconColor,
                    ),
                  ),
                  const SizedBox(height: 24),
                  GestureDetector(
                    onTap: () {
                      // TODO: Navigate to add address page
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.add_circle_outline,
                            color: AppColor.primaryColor),
                        const SizedBox(width: 8),
                        Text(
                          "Thêm địa điểm giao hàng",
                          style: AppTextStyle.montStyle.copyWith(
                            color: AppColor.primaryColor,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                            decorationColor: AppColor.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: AppPadding.pageHorizontalPadding,
                    child: Text(
                      "Địa điểm giao hàng".toUpperCase(),
                      style: AppTextStyle.headerStyle,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    separatorBuilder: (context, index) => const Divider(),
                    itemCount: addresses.length,
                    itemBuilder: (context, index) {
                      final address = addresses[index];
                      final isSelected = selectedAddress?.id == address.id;

                      return Container(
                        color: isSelected
                            ? AppColor.primaryColor.withOpacity(0.05)
                            : Colors.transparent,
                        child: Stack(
                          children: [
                            UserAddressItem(
                              userName: address.receiverName,
                              userPhone: address.receiverPhone,
                              detailedAddress: address.receiverAddress,
                              provinceName: address.provinceName,
                              districtName: address.districtName,
                              wardName: address.wardName,
                              isDefaultAddress: address.isDefault == 1,
                              onTap: () {
                                context.pop(address);
                              },
                            ),
                            if (isSelected)
                              Positioned(
                                right: 16,
                                top: 16,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: AppColor.primaryColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  const Divider(color: AppColor.greyBorderColor),
                  const SizedBox(height: 8),
                  Center(
                    child: GestureDetector(
                      onTap: () {
                        // TODO: Navigate to add address page
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.add_circle_outline,
                              color: AppColor.primaryColor),
                          const SizedBox(width: 8),
                          Text(
                            "Thêm địa điểm giao hàng",
                            style: AppTextStyle.montStyle.copyWith(
                              color: AppColor.primaryColor,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColor.primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
    );
  }
}
