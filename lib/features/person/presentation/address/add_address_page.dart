import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/core/utils/picker_helper.dart';
import 'package:tekka_flutter_project/features/person/logic/update_address/update_address_bloc.dart';
import 'package:tekka_flutter_project/models/address/district_model.dart';
import 'package:tekka_flutter_project/models/address/province_model.dart';
import 'package:tekka_flutter_project/models/address/ward_model.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_icon_button.dart';
import 'package:tekka_flutter_project/widgets/my_text_field.dart';

class AddAddressPage extends StatefulWidget {
  final String receiverName;
  final String receiverPhone;
  final String provinceCode;
  final String provinceName;
  final String districtCode;
  final String districtName;
  final String wardCode;
  final String wardName;
  final String detailedAddress;
  final bool? isDefault;
  final int addressId;
  const AddAddressPage({
    super.key,
    this.receiverName = "",
    this.receiverPhone = "",
    this.provinceCode = "",
    this.provinceName = "",
    this.districtCode = "",
    this.districtName = "",
    this.wardCode = "",
    this.wardName = "",
    this.detailedAddress = "",
    this.addressId = -1,
    this.isDefault,
  });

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

  String provinceCode = "";
  String districtCode = "";
  String wardCode = "";

  @override
  void initState() {
    _nameController.text = widget.receiverName;
    _phoneController.text = widget.receiverPhone;
    _provinceController.text = widget.provinceName;
    _districtController.text = widget.districtName;
    _wardController.text = widget.wardName;
    _detailedAddressController.text = widget.detailedAddress;
    provinceCode = widget.provinceCode;
    districtCode = widget.districtCode;
    wardCode = widget.wardCode;

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: MyAppBar(
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: MyIconButton(
              iconUrl: AppString.deleteIcon,
              size: 24,
              onTap: () {
                _showDeleteDialog(context);
              },
            ),
          ),
        ],
      ),
      body: Padding(
        padding: AppPadding.pageHorizontalPadding,
        child: SingleChildScrollView(
          child: BlocConsumer<UpdateAddressBloc, UpdateAddressState>(
            listener: (context, state) {
              if (state is Error) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.errorMessage)),
                );
                context.read<UpdateAddressBloc>().add(const UpdateAddressEvent.reset());
              }
              if (state is Loaded && state.message != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.message!)),
                );
              }
            },
            builder: (context, state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.addressId == -1
                        ? "Thêm địa điểm mới".toUpperCase()
                        : "Thay đổi địa điểm".toUpperCase(),
                    style: AppTextStyle.headerStyle,
                  ),
                  const SizedBox(height: 24),
                  MyTextField(
                    controller: _nameController,
                    label: "Họ và tên",
                    errorText: state.nameError,
                  ),
                  const SizedBox(height: 16),
                  MyTextField(
                    controller: _phoneController,
                    label: "Số điện thoại",
                    errorText: state.phoneError,
                  ),
                  const SizedBox(height: 16),
                  MyTextField(
                    controller: _provinceController,
                    isReadOnly: true,
                    errorText: state.provinceError,
                    label: "Tỉnh/Thành phố",
                    suffixIcon: AppString.arrowDown,
                    onTap: () async {
                      final bloc = context.read<UpdateAddressBloc>();
                      // final selectedProvince =
                      //     await showProvincePicker(context, state.provinces);
                      // if (selectedProvince != null) {
                      //   _provinceController.text = selectedProvince.name;
                      //   context.read<UpdateAddressBloc>().add(
                      //       UpdateAddressEvent.chooseProvince(
                      //           selectedProvince));
                      // }
                      if (bloc.state.provinces.isEmpty) {
                        bloc.add(const UpdateAddressEvent.getProvinces());
                        await Future.doWhile(() async {
                          await Future.delayed(
                              const Duration(milliseconds: 200));
                          return bloc.state.provinces.isEmpty;
                        });
                      }

                      final selectedProvince = await showProvincePicker(
                          context, bloc.state.provinces);

                      if (selectedProvince != null) {
                        _provinceController.text = selectedProvince.name;
                        provinceCode = selectedProvince.code;
                        bloc.add(UpdateAddressEvent.chooseProvince(
                            selectedProvince));
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  MyTextField(
                    isReadOnly: true,
                    controller: _districtController,
                    errorText: state.districtError,
                    label: "Quận/Huyện",
                    suffixIcon: AppString.arrowDown,
                    onTap: () async {
                      final selectedDistrict =
                          await showDistrictPicker(context, state.districts);
                      if (selectedDistrict != null) {
                        _districtController.text = selectedDistrict.name;
                        districtCode = selectedDistrict.code;
                        context.read<UpdateAddressBloc>().add(
                            UpdateAddressEvent.chooseDistrict(
                                selectedDistrict));
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  MyTextField(
                    controller: _wardController,
                    isReadOnly: true,
                    label: "Phường/Xã",
                    errorText: state.wardError,
                    suffixIcon: AppString.arrowDown,
                    onTap: () async {
                      final selectedWard =
                          await showWardPicker(context, state.wards);
                      if (selectedWard != null) {
                        _wardController.text = selectedWard.name;
                        wardCode = selectedWard.code;
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  MyTextField(
                    controller: _detailedAddressController,
                    label: "Tên đường, Số nhà",
                    errorText: state.addressError,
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
                        value: widget.isDefault ?? state.isSelectedDefault,
                        onChanged: (value) {
                          context.read<UpdateAddressBloc>().add(
                              UpdateAddressEvent.toggleDefaultAddress(value));
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  state is Loading
                      ? const Center(child: CircularProgressIndicator(
                        color: AppColor.primaryColor,
                      ))
                      : Center(
                          child: MyButton(
                            width: size.width * 0.5,
                            label: "Lưu",
                            onTap: () {
                              if (widget.addressId != -1) {
                                // update address
                                context.read<UpdateAddressBloc>().add(
                                      UpdateAddressEvent.updateAddress(
                                        addressId: widget.addressId,
                                        name: _nameController.text,
                                        phone: _phoneController.text,
                                        provinceName: _provinceController.text,
                                        provinceCode: provinceCode,
                                        districtName: _districtController.text,
                                        districtCode: districtCode,
                                        wardName: _wardController.text,
                                        wardCode: wardCode,
                                        detailedAddress:
                                            _detailedAddressController.text,
                                        isDefaultAddress:
                                            state.isSelectedDefault,
                                      ),
                                    );
                              } else {
                                // create new address
                                context.read<UpdateAddressBloc>().add(
                                      UpdateAddressEvent.createAddress(
                                        name: _nameController.text,
                                        phone: _phoneController.text,
                                        provinceName: _provinceController.text,
                                        provinceCode: provinceCode,
                                        districtName: _districtController.text,
                                        districtCode: districtCode,
                                        wardName: _wardController.text,
                                        wardCode: wardCode,
                                        detailedAddress:
                                            _detailedAddressController.text,
                                        isDefaultAddress:
                                            state.isSelectedDefault,
                                      ),
                                    );
                              }
                            },
                          ),
                        ),
                  const SizedBox(height: 24),
                ],
              );
            },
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
      title: "Tỉnh/Thành phố",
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
      title: "Quận/Huyện",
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
      title: "Phường/Xã",
      items: wards,
      labelBuilder: (item) => item.name,
      initialValue: selectedWards,
      keyword: keyword,
    );
  }

  void _showDeleteDialog(BuildContext context) {
    final bloc = context.read<UpdateAddressBloc>();
    showDialog(
      context: context,
      builder: (context) => BlocProvider.value(
        value: bloc,
        child: Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
            side: const BorderSide(
              color: AppColor.primaryColor,
              width: 1.0,
            ),
          ),
          insetPadding: AppPadding.pageHorizontalPadding,
          child: Container(
            padding: AppPadding.pageHorizontalPadding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20.0),
              color: Colors.white,
            ),
            child: BlocBuilder<UpdateAddressBloc, UpdateAddressState>(
              builder: (context, state) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: IconButton(
                        icon: const Icon(Icons.close,
                            color: AppColor.primaryColor),
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                    Center(
                      child: Text(
                        "CẢNH BÁO",
                        style: AppTextStyle.titleStyle.copyWith(
                          fontSize: 20,
                          color: AppColor.primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16.0),
                    Text(
                      "Bạn có chắc chắn muốn xóa địa điểm này không?",
                      style: AppTextStyle.contentStyle.copyWith(
                        fontSize: 16.0,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        MyButton(
                          width: 100.0,
                          label: "Hủy",
                          buttonColor: AppColor.alertColor,
                          onTap: () {
                            Navigator.of(context).pop();
                          },
                        ),
                        const SizedBox(width: 16.0),
                        MyButton(
                          width: 100.0,
                          label: "Xác nhận",
                          onTap: () {
                            context.read<UpdateAddressBloc>().add(
                                  UpdateAddressEvent.deleteAddress(
                                      widget.addressId),
                                );
                            Navigator.of(context).pop();
                            Navigator.of(context).pop();
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16.0),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
