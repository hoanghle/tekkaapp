import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/core/utils/picker_helper.dart';
import 'package:tekka_flutter_project/models/address/district_model.dart';
import 'package:tekka_flutter_project/models/address/province_model.dart';
import 'package:tekka_flutter_project/models/address/ward_model.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_text_field.dart';

class AddAddressPage extends StatefulWidget {
  const AddAddressPage({super.key});

  @override
  State<AddAddressPage> createState() => _AddAddressPageState();
}

class _AddAddressPageState extends State<AddAddressPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _provinceController = TextEditingController();
  final TextEditingController _districtController = TextEditingController();
  final TextEditingController _wardController = TextEditingController();
  final TextEditingController _detailedAddressController =
      TextEditingController();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: const MyAppBar(),
      body: Padding(
        padding: AppPadding.pageHorizontalPadding,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Địa chỉ mới".toUpperCase(),
                style: AppTextStyle.headerStyle,
              ),
              const SizedBox(height: 24),
              MyTextField(
                controller: _nameController,
                label: "Họ và tên",
              ),
              const SizedBox(height: 16),
              MyTextField(
                controller: _phoneController,
                label: "Số điện thoại",
              ),
              const SizedBox(height: 16),
              MyTextField(
                controller: _provinceController,
                isReadOnly: true,
                label: "Tỉnh/Thành phố",
                
              ),
              const SizedBox(height: 16),
              MyTextField(
                isReadOnly: true,
                controller: _districtController,
                label: "Quận/Huyện",
              ),
              const SizedBox(height: 16),
              MyTextField(
                controller: _wardController,
                isReadOnly: true,
                label: "Phường/Xã",
              ),
              const SizedBox(height: 16),
              MyTextField(
                controller: _detailedAddressController,
                label: "Tên đường, Số nhà",
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Đặt làm địa chỉ mặc định",
                    style: AppTextStyle.contentStyle,
                  ),
                  Switch(
                    value: false,
                    onChanged: (value) {},
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Center(
                child: MyButton(
                  width: size.width * 0.5,
                  label: "Lưu",
                  onTap: () {},
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<Province?> showProvincePicker(
    BuildContext context,
    List<Province> provinces, {
    Province? selectedProvince,
    String? keyword,
  }) async {
    return await showPicker<Province>(
      context: context,
      title: "Chọn Tỉnh/Thành phố",
      items: provinces,
      labelBuilder: (item) => item.name,
      initialValue: selectedProvince,
      keyword: keyword,
    );
  }

  Future<District?> showDistrictPicker(
    BuildContext context,
    List<District> districts, {
    District? selectedDistrict,
    String? keyword,
  }) async {
    return await showPicker<District>(
      context: context,
      title: "Chọn Quận/Huyện",
      items: districts,
      labelBuilder: (item) => item.name,
      initialValue: selectedDistrict,
      keyword: keyword,
    );
  }

  Future<Ward?> showWardPicker(
    BuildContext context,
    List<Ward> wards, {
    Ward? selectedWards,
    String? keyword,
  }) async {
    return await showPicker<Ward>(
      context: context,
      title: "Chọn Phường/Xã",
      items: wards,
      labelBuilder: (item) => item.name,
      initialValue: selectedWards,
      keyword: keyword,
    );
  }
}
