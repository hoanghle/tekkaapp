import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';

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
                context.pushNamed('add-address-page');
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
    return Padding(
      padding: AppPadding.pageHorizontalPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text("Phan Nia Phan",
                  style: AppTextStyle.contentStyle
                      .copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(width: 8),
              Text("(0123456789)",
                  style: AppTextStyle.contentStyle.copyWith(color: Colors.grey))
            ],
          ),
          const SizedBox(height: 8),
          Text(
            "74A, đường số 6, Linh Trung",
            style: AppTextStyle.contentStyle.copyWith(
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Phường Linh Trung, Thành phố Thủ Đức, Thành phố Hồ Chí Minh",
            style: AppTextStyle.contentStyle.copyWith(
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          Visibility(
            child: Container(
              width: size.width * 0.2,
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                border: Border.all(color: AppColor.primaryColor),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Center(
                child: Text(
                  "Mặc định",
                  style: AppTextStyle.contentStyle.copyWith(
                    fontSize: 12,
                    color: AppColor.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
