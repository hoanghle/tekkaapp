import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';
import 'package:tekka_flutter_project/widgets/my_area_text_field.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_outline_button.dart';
import 'package:tekka_flutter_project/widgets/my_text_field.dart';

class CreateVoucherPage extends StatefulWidget {
  const CreateVoucherPage({super.key});

  @override
  State<CreateVoucherPage> createState() => _CreateVoucherPageState();
}

class _CreateVoucherPageState extends State<CreateVoucherPage> {
  final TextEditingController _valueController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _quantityPerPersonController =
      TextEditingController();
  final TextEditingController _totalQuantityController =
      TextEditingController();
  final TextEditingController _timeStartController = TextEditingController();
  final TextEditingController _timeEndController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: const MyAppBar(),
      body: Padding(
        padding: AppPadding.pageHorizontalPadding,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Tạo voucher".toUpperCase(),
                  style: AppTextStyle.headerStyle),
              const SizedBox(height: 24),
              MyTextField(
                controller: _nameController,
                label: "Tên chương trình",
              ),
              const SizedBox(height: 16),
              const Text(
                "Loại voucher",
                style: AppTextStyle.contentStyle,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  MyOutlineButton(
                    label: "Toàn cửa hàng",
                    onTap: () {},
                  ),
                  const SizedBox(width: 16),
                  MyOutlineButton(
                    label: "Sản phẩm",
                    onTap: () {},
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                "Áp dụng cho nhóm sản phẩm",
                style: AppTextStyle.contentStyle,
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () {
                  context.pushNamed('choose-voucher-product-page');
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColor.greyBorderColor),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Tất cả sản phẩm trong cửa hàng",
                        style: AppTextStyle.subTitleStyle,
                      ),
                      Image.asset(
                        AppString.arrowRight,
                        width: 24,
                        height: 24,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                "Thiết lập mã giảm giá",
                style: AppTextStyle.contentStyle,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  MyOutlineButton(
                    label: "Mức giảm",
                    onTap: () {},
                  ),
                  const SizedBox(width: 16),
                  MyOutlineButton(
                    label: "Theo %",
                    onTap: () {},
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildInforBoxSection(
                title: "Mã code",
                controller: _codeController,
              ),
              _buildInforBoxSection(
                title: "Mức giảm",
                controller: _valueController,
              ),
              _buildInforBoxSection(
                title: "Số lượng",
                controller: _totalQuantityController,
              ),
              _buildInforBoxSection(
                title: "Lượt sử dụng/Người",
                controller: _quantityPerPersonController,
              ),
              _buildInforBoxSection(
                title: "Thời gian bắt đầu",
                controller: _timeStartController,
              ),
              _buildInforBoxSection(
                title: "Thời gian kết thúc",
                controller: _timeEndController,
              ),
              const Text(
                "Mô tả: ",
                style: AppTextStyle.contentStyle,
              ),
              const SizedBox(height: 8),
              MyAreaTextField(
                controller: _descriptionController,
                maxLines: 5,
              ),
              const SizedBox(height: 20),
              MyButton(
                label: "Xác nhận",
                onTap: () {},
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInforBoxSection({
    required String title,
    TextEditingController? controller,
    int maxLines = 1,
    int? maxLength,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              "$title: ",
              style: AppTextStyle.contentStyle,
            ),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              maxLines: maxLines,
              maxLength: maxLength,
              decoration: const InputDecoration(
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(8.0)),
                  borderSide: BorderSide(
                    color: AppColor.greyBorderColor,
                    width: 1.0,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(8.0)),
                  borderSide: BorderSide(
                    color: AppColor.primaryColor,
                    width: 1.0,
                  ),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(8.0)),
                  borderSide: BorderSide(
                    color: AppColor.alertColor,
                    width: 1.0,
                  ),
                ),
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  vertical: 10.0,
                  horizontal: 8.0,
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
