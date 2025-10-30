import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_product_option_item.dart';
import 'package:tekka_flutter_project/widgets/my_text_field.dart';

class ChooseVoucherProductPage extends StatefulWidget {
  const ChooseVoucherProductPage({super.key});

  @override
  State<ChooseVoucherProductPage> createState() =>
      _ChooseVoucherProductPageState();
}

class _ChooseVoucherProductPageState extends State<ChooseVoucherProductPage> {
  final TextEditingController _searchController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const MyAppBar(),
      body: Padding(
        padding: AppPadding.pageHorizontalPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Chọn sản phẩm".toUpperCase(),
                style: AppTextStyle.headerStyle),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Checkbox(
                  value: false,
                  onChanged: (value) {},
                ),
                const Text("Chọn tất cả", style: AppTextStyle.contentStyle),
              ],
            ),
            MyTextField(
              controller: _searchController,
              hintText: "Tìm kiếm sản phẩm",
            ),
            const SizedBox(height: 24),
            MyProductOption(),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        height: 70,
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xffD1D1D6).withOpacity(0.2),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 2,
              blurRadius: 2,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                const Expanded(
                  flex: 3,
                  child: Text(
                    "Đã chọn 0 sản phẩm",
                    style: AppTextStyle.contentStyle,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: MyButton(
                    label: "Xác nhận",
                    onTap: () {},
                    height: 40,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

