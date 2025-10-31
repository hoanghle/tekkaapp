import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/person/logic/voucher/admin_voucher/admin_voucher_bloc.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';
import 'package:tekka_flutter_project/widgets/my_area_text_field.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_option_button.dart';
import 'package:tekka_flutter_project/widgets/my_text_field.dart';

class CreateVoucherPage extends StatefulWidget {
  const CreateVoucherPage({super.key});

  @override
  State<CreateVoucherPage> createState() => _CreateVoucherPageState();
}

class _CreateVoucherPageState extends State<CreateVoucherPage> {
  final TextEditingController _valueController = TextEditingController();
  final TextEditingController _maxValueDiscountController =
      TextEditingController();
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
          child: BlocBuilder<AdminVoucherBloc, AdminVoucherState>(
            builder: (context, state) {
              return Column(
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
                      MyOptionButton(
                        label: "Toàn cửa hàng",
                        isSelected: state.selectedScopeValue == 1,
                        onTap: () {
                          context.read<AdminVoucherBloc>().add(
                              const AdminVoucherEvent.chooseScopeVoucher(
                                  value: 1));
                        },
                      ),
                      const SizedBox(width: 16),
                      MyOptionButton(
                        label: "Sản phẩm",
                        isSelected: state.selectedScopeValue == 2,
                        onTap: () {
                          context.read<AdminVoucherBloc>().add(
                              const AdminVoucherEvent.chooseScopeVoucher(
                                  value: 2));
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (state.selectedScopeValue == 2)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: () {
                            // final bloc = context.read<AdminVoucherBloc>();
                            context.pushNamed(
                              'apply-voucher-scope-page',
                              // extra: bloc,
                            );
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16.0),
                            decoration: BoxDecoration(
                              border:
                                  Border.all(color: AppColor.greyBorderColor),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  "Chọn sản phẩm",
                                  style: AppTextStyle.contentStyle,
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
                      ],
                    ),
                  const Text(
                    "Thiết lập mã giảm giá",
                    style: AppTextStyle.contentStyle,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      MyOptionButton(
                        label: "Mức giảm",
                        isSelected: state.selectedTypeValue == 1,
                        onTap: () {
                          context.read<AdminVoucherBloc>().add(
                              const AdminVoucherEvent.chooseTypeVoucher(
                                  value: 1));
                        },
                      ),
                      const SizedBox(width: 16),
                      MyOptionButton(
                        label: "Theo %",
                        isSelected: state.selectedTypeValue == 2,
                        onTap: () {
                          context.read<AdminVoucherBloc>().add(
                              const AdminVoucherEvent.chooseTypeVoucher(
                                  value: 2));
                        },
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
                    prefix: Text(
                      state.selectedTypeValue != null ? state.selectedTypeValue == 2 ? "%" : "đ" : "",
                      style: AppTextStyle.contentStyle.copyWith(color: Colors.grey),
                    ),
                  ),
                  _buildInforBoxSection(
                    title: "Mức giảm tối đa",
                    prefix: Text("đ", style: AppTextStyle.contentStyle.copyWith(color: Colors.grey)),
                    controller: _maxValueDiscountController,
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
              );
            },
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
    Widget? prefix,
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
              decoration: InputDecoration(
                prefixIcon: prefix != null
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(8.0, 13.0, 0.0, 13.0),
                        child: prefix,
                      )
                    : null,
                enabledBorder: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(8.0)),
                  borderSide: BorderSide(
                    color: AppColor.greyBorderColor,
                    width: 1.0,
                  ),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(8.0)),
                  borderSide: BorderSide(
                    color: AppColor.primaryColor,
                    width: 1.0,
                  ),
                ),
                errorBorder: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(8.0)),
                  borderSide: BorderSide(
                    color: AppColor.alertColor,
                    width: 1.0,
                  ),
                ),
                isDense: false,
                contentPadding: const EdgeInsets.symmetric(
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
