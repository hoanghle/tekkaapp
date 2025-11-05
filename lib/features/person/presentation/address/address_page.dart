import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/person/logic/update_address/update_address_bloc.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';
import 'package:tekka_flutter_project/widgets/my_user_address_item.dart';

class AddressPage extends StatefulWidget {
  const AddressPage({super.key});

  @override
  State<AddressPage> createState() => _AddressPageState();
}

class _AddressPageState extends State<AddressPage> {
  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: const MyAppBar(),
      body: Column(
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
          _buildAddressItem(size),
          const SizedBox(height: 8),
          const Divider(color: AppColor.greyBorderColor),
          const SizedBox(height: 8),
          Center(
            child: GestureDetector(
              onTap: () {
                final bloc = context.read<UpdateAddressBloc>();
                context.pushNamed('add-address-page', extra: bloc);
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
        ],
      ),
    );
  }

  Widget _buildAddressItem(Size size) {
    return BlocConsumer<UpdateAddressBloc, UpdateAddressState>(
      listener: (context, state) {},
      builder: (context, state) {
        if (state is Initial) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColor.primaryColor,
            ),
          );
        }
        return ListView.separated(
          shrinkWrap: true,
          separatorBuilder: (context, index) => const Divider(),
          itemCount: state.listUserAddress.length,
          itemBuilder: (context, index) {
            final address = state.listUserAddress[index];
            return UserAddressItem(
              userName: address.receiverName,
              userPhone: address.receiverPhone,
              detailedAddress: address.receiverAddress,
              provinceName: address.provinceName,
              districtName: address.districtName,
              wardName: address.wardName,
              isDefaultAddress: address.isDefault == 1 ? true : false,
              onTap: () {
                final bloc = context.read<UpdateAddressBloc>();
                context.pushNamed('add-address-page', extra: bloc, queryParameters: {
                  'receiverName': address.receiverName,
                  'receiverPhone': address.receiverPhone,
                  'receiverAddress': address.receiverAddress,
                  'provinceName': address.provinceName,
                  'districtName': address.districtName,
                  'wardName': address.wardName,
                  'isDefault': address.isDefault.toString(),
                  'addressId': address.id.toString(),
                  'provinceCode': address.provinceCode,
                  'districtCode': address.districtCode,
                  'wardCode': address.wardCode
                });
              },
            );
          },
        );
      },
    );
  }
}
