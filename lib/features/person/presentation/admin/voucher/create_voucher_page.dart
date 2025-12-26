import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/person/logic/voucher/admin_voucher/admin_voucher_bloc.dart';
import 'package:tekka_flutter_project/models/voucher/voucher.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';
import 'package:tekka_flutter_project/widgets/my_area_text_field.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_option_button.dart';
import 'package:tekka_flutter_project/widgets/my_text_field.dart';

class CreateVoucherPage extends StatefulWidget {
  final Voucher? voucher;
  final bool isCreateAgain;
  const CreateVoucherPage({
    super.key,
    this.voucher,
    this.isCreateAgain = false,
  });

  @override
  State<CreateVoucherPage> createState() => _CreateVoucherPageState();
}

class _CreateVoucherPageState extends State<CreateVoucherPage> {
  final TextEditingController _valueController = TextEditingController();
  final TextEditingController _maxValueDiscountController =
      TextEditingController();
  final TextEditingController _minValueDiscountController =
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
  void initState() {
    if (widget.voucher != null) {
      _nameController.text = widget.voucher!.name;
      _codeController.text = widget.voucher!.code;
      _valueController.text = widget.voucher!.value.toStringAsFixed(0);
      _quantityPerPersonController.text =
          widget.voucher!.userLimit.toStringAsFixed(0);
      _totalQuantityController.text =
          widget.voucher!.usageLimit.toStringAsFixed(0);
      _timeStartController.text =
          DateFormat("dd/MM/yyyy HH:mm").format(widget.voucher!.timeStart);
      _timeEndController.text =
          DateFormat("dd/MM/yyyy HH:mm").format(widget.voucher!.timeEnd);
      _descriptionController.text = widget.voucher!.description;
      _minValueDiscountController.text =
          widget.voucher!.minOrderValue.toStringAsFixed(0);
      _maxValueDiscountController.text =
          widget.voucher!.maxDiscount.toStringAsFixed(0);

      if (widget.voucher != null) {
        context.read<AdminVoucherBloc>().add(
            AdminVoucherEvent.setInitialInformations(voucher: widget.voucher!));
      }
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: const MyAppBar(),
      body: Padding(
        padding: AppPadding.pageHorizontalPadding,
        child: SingleChildScrollView(
          child: BlocConsumer<AdminVoucherBloc, AdminVoucherState>(
            listener: (context, state) {
              if (state is Error) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.errorMessage),
                  ),
                );
              }
              if (state is Loaded && state.message != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message!),
                  ),
                );
                context.pop();
              }
            },
            builder: (context, state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      widget.voucher != null
                          ? "Chỉnh sửa voucher".toUpperCase()
                          : "Tạo voucher".toUpperCase(),
                      style: AppTextStyle.headerStyle),
                  const SizedBox(height: 24),
                  MyTextField(
                    controller: _nameController,
                    label: "Tên chương trình",
                    errorText: state.nameError,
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
                        isSelected: state.selectedScopeValue == 0,
                        onTap: () {
                          context.read<AdminVoucherBloc>().add(
                              const AdminVoucherEvent.chooseScopeVoucher(
                                  value: 0));
                        },
                      ),
                      const SizedBox(width: 16),
                      MyOptionButton(
                        label: "Sản phẩm",
                        isSelected: state.selectedScopeValue == 1,
                        onTap: () {
                          context.read<AdminVoucherBloc>().add(
                              const AdminVoucherEvent.chooseScopeVoucher(
                                  value: 1));
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (state.selectedScopeValue == 1)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: () {
                            final Map<String, dynamic> body = {
                              "product_ids": state.productIds,
                              "bloc": context.read<AdminVoucherBloc>(),
                            };
                            context.pushNamed(
                              'apply-voucher-scope-page',
                              extra: body,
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
                                Text(
                                  state.productIds.isNotEmpty
                                      ? "Đã chọn ${state.productIds.length} sản phẩm"
                                      : "Chọn sản phẩm",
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
                        isSelected: state.selectedTypeValue == 0,
                        onTap: () {
                          context.read<AdminVoucherBloc>().add(
                              const AdminVoucherEvent.chooseTypeVoucher(
                                  value: 0));
                        },
                      ),
                      const SizedBox(width: 16),
                      MyOptionButton(
                        label: "Theo %",
                        isSelected: state.selectedTypeValue == 1,
                        onTap: () {
                          context.read<AdminVoucherBloc>().add(
                              const AdminVoucherEvent.chooseTypeVoucher(
                                  value: 1));
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Thiết lập cách nhận voucher",
                    style: AppTextStyle.contentStyle,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      MyOptionButton(
                        label: "Tự động",
                        isSelected: state.selectedTypeReceive == 0,
                        onTap: () {
                          context.read<AdminVoucherBloc>().add(
                              const AdminVoucherEvent.chooseTypeReceive(
                                  value: 0));
                        },
                      ),
                      const SizedBox(width: 16),
                      MyOptionButton(
                        label: "Thủ công",
                        isSelected: state.selectedTypeReceive == 1,
                        onTap: () {
                          context.read<AdminVoucherBloc>().add(
                              const AdminVoucherEvent.chooseTypeReceive(
                                  value: 1));
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildInforBoxSection(
                    title: "Mã code",
                    controller: _codeController,
                    errorText: state.codeError,
                  ),
                  _buildInforBoxSection(
                    title: "Giá trị giảm",
                    controller: _valueController,
                    errorText: state.valueError,
                    hintText: "0",
                    prefix: Text(
                      state.selectedTypeValue == 1 ? "%" : "đ",
                      style: AppTextStyle.contentStyle
                          .copyWith(color: Colors.grey),
                    ),
                  ),
                  _buildInforBoxSection(
                    title: "Giá trị đơn hàng tối thiểu để sử dụng voucher",
                    errorText: state.minOrderValueError,
                    prefix: Text("đ",
                        style: AppTextStyle.contentStyle
                            .copyWith(color: Colors.grey)),
                    controller: _minValueDiscountController,
                    hintText: "0",
                  ),
                  if (state.selectedTypeValue == 1)
                    _buildInforBoxSection(
                      title: "Mức giảm tối đa (tùy chọn)",
                      prefix: Text("đ",
                          style: AppTextStyle.contentStyle
                              .copyWith(color: Colors.grey)),
                      controller: _maxValueDiscountController,
                      hintText: "0",
                      errorText: state.maxDiscountValueError,
                    ),
                  _buildInforBoxSection(
                    title: "Số lượng",
                    errorText: state.amountError,
                    controller: _totalQuantityController,
                    hintText: "0",
                  ),
                  _buildInforBoxSection(
                    title: "Lượt sử dụng/Người",
                    errorText: state.amountPerPersionError,
                    controller: _quantityPerPersonController,
                    hintText: "0",
                  ),
                  _buildInforBoxSection(
                    title: "Thời gian bắt đầu",
                    errorText: state.timeStartError,
                    controller: _timeStartController,
                    isDateTimeBox: true,
                  ),
                  _buildInforBoxSection(
                    title: "Thời gian kết thúc",
                    errorText: state.timeEndError,
                    controller: _timeEndController,
                    isDateTimeBox: true,
                  ),
                  const Text(
                    "Điều kiện sử dụng: ",
                    style: AppTextStyle.contentStyle,
                  ),
                  const SizedBox(height: 8),
                  MyAreaTextField(
                    controller: _descriptionController,
                    maxLines: 5,
                  ),
                  const SizedBox(height: 20),
                  state is Loading
                      ? const Center(
                          child: CircularProgressIndicator(
                              color: AppColor.primaryColor),
                        )
                      : MyButton(
                          label: "Xác nhận",
                          onTap: () {
                            // create new voucher
                            if (widget.voucher == null ||
                                widget.isCreateAgain == true) {
                              context
                                  .read<AdminVoucherBloc>()
                                  .add(AdminVoucherEvent.createVoucher(
                                    name: _nameController.text,
                                    code: _codeController.text,
                                    value: _valueController.text,
                                    type: state.selectedTypeValue,
                                    applyScope: state.selectedScopeValue,
                                    minOrderValue:
                                        _minValueDiscountController.text,
                                    maxDiscountValue:
                                        _maxValueDiscountController.text,
                                    totalQuantity:
                                        _totalQuantityController.text,
                                    userLimtValue:
                                        _quantityPerPersonController.text,
                                    timeStart: _timeStartController.text,
                                    timeEnd: _timeEndController.text,
                                    description: _descriptionController.text,
                                    productIds: state.productIds,
                                  ));
                            } else {
                              // edit voucher, if user does not change infor, we get the old one
                              context
                                  .read<AdminVoucherBloc>()
                                  .add(AdminVoucherEvent.updateVoucher(
                                    id: widget.voucher!.id,
                                    name: _nameController.text,
                                    code: _codeController.text,
                                    value: _valueController.text,
                                    type: state.selectedTypeValue,
                                    applyScope: state.selectedScopeValue,
                                    minOrderValue:
                                        _minValueDiscountController.text,
                                    maxDiscountValue:
                                        _maxValueDiscountController.text,
                                    totalQuantity:
                                        _totalQuantityController.text,
                                    userLimtValue:
                                        _quantityPerPersonController.text,
                                    timeStart: _timeStartController.text,
                                    timeEnd: _timeEndController.text,
                                    description: _descriptionController.text,
                                    productIds: state.productIds,
                                  ));
                            }
                          },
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
    String? errorText,
    String? hintText,
    bool isDateTimeBox = false,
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
              readOnly: isDateTimeBox,
              controller: controller,
              maxLines: maxLines,
              maxLength: maxLength,
              decoration: InputDecoration(
                errorText: errorText,
                hintText: hintText,
                hintStyle:
                    AppTextStyle.contentStyle.copyWith(color: Colors.grey),
                prefixIcon: prefix != null
                    ? Padding(
                        padding:
                            const EdgeInsets.fromLTRB(8.0, 13.0, 0.0, 13.0),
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
              onTap: () {
                if (isDateTimeBox) {
                  _pickDateTime(context).then((value) {
                    if (value != null) {
                      controller!.text =
                          DateFormat('dd/MM/yyyy HH:mm').format(value);
                    }
                  });
                }
              },
            ),
          )
        ],
      ),
    );
  }

  Future<DateTime?> _pickDateTime(BuildContext context,
      {DateTime? initialDate}) async {
    final date = await showDatePicker(
      context: context,
      initialDate: initialDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (date == null) return null;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null) return null;

    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }
}
