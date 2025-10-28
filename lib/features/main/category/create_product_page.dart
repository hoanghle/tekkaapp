import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/constants/ui_values.dart';
import '../../../widgets/my_back_header.dart';
import '../../../widgets/my_button.dart';
import '../../../widgets/my_dropdown_button.dart';
import '../../../widgets/my_text_field.dart';
import '../category/bloc/category_bloc.dart';

class CreateProductPage extends StatefulWidget {
  const CreateProductPage({Key? key}) : super(key: key);

  @override
  State<CreateProductPage> createState() => _CreateProductPageState();
}

class _CreateProductPageState extends State<CreateProductPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final bloc = context.read<CategoryBloc>();

    if (bloc.state.categories == null || bloc.state.categories!.isEmpty) {
      bloc.add(const CategoryEvent.getAllCategories());
    }

    final temp = bloc.state.tempProductInfo;
    if (temp != null && temp.name.isNotEmpty) {
      _nameController.text = temp.name;
      _priceController.text = temp.price > 0 ? temp.price.toString() : '';
      _amountController.text = temp.amount > 0 ? temp.amount.toString() : '';
      _discountController.text =
          temp.discount > 0 ? temp.discount.toString() : '';
      _descController.text = temp.description;

      // Debug: Print image path in initState
      print('Debug - Image path in initState: ${temp.imageUrl}');
      if (temp.imageUrl != null && temp.imageUrl!.isNotEmpty) {
        print(
            'Debug - File exists in initState: ${File(temp.imageUrl!).existsSync()}');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size myScreen = MediaQuery.of(context).size;

    final imagePath =
        context.read<CategoryBloc>().state.tempProductInfo?.imageUrl;
    print('Debug - Image path in build: $imagePath');
    if (imagePath != null && imagePath.isNotEmpty) {
      print('Debug - File exists: ${File(imagePath).existsSync()}');
    }

    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      body: BlocConsumer<CategoryBloc, CategoryState>(
        listener: (context, state) {
          state.maybeWhen(
            orElse: () {},
            error: (message, tempProductInfo) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(message),
                  backgroundColor: Colors.red,
                ),
              );
            },
            success: (message, tempProductInfo) {
              // Hiển thị thông báo thành công
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(message),
                  backgroundColor: Colors.green,
                  duration: const Duration(seconds: 2),
                ),
              );
              
              // Nếu có productId (từ flow cũ) → Navigate sang trang tạo variants
              // Nếu không (flow mới) → Đã tạo xong product + attributes + variants
              if (tempProductInfo?.productId != null && 
                  tempProductInfo!.tempVariants.isEmpty) {
                // Flow cũ: Chưa có variants, navigate sang trang tạo
                print('✅ Navigating to add-product-variant-page with productId: ${tempProductInfo.productId}');
                context.pushNamed(
                  'add-product-variant-page',
                  extra: tempProductInfo,
                );
              } else {
                // Flow mới: Đã tạo xong tất cả, quay về home
                print('✅ Product created successfully, navigating back');
                Future.delayed(const Duration(seconds: 1), () {
                  if (context.mounted && Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  } else {
                    // Nếu không thể pop, navigate về home
                    context.go('/');
                  }
                });
              }
            },
          );
        },
        builder: (context, state) {
          print('🔄 State changed - Type: ${state.runtimeType}');
          print('📋 Categories count: ${state.categories?.length ?? 0}');
          print('📋 Subcategories count: ${state.subCategories?.length ?? 0}');
          print(
              '📋 Selected Category ID: ${state.tempProductInfo?.categoryId}');
          print(
              "🧩 tempAttributes in CreateProductPage: ${state.tempProductInfo?.tempAttributes}");
          final bloc = context.read<CategoryBloc>();
          final categories = state.categories ?? [];
          final subCats = state.subCategories ?? [];
          final selectedCategoryId =
              state.tempProductInfo?.categoryId ?? state.selectedParentId;
          final validCategoryIds = subCats.map((c) => c.id).toList();
          final safeSelectedId = validCategoryIds.contains(selectedCategoryId)
              ? selectedCategoryId
              : null;
          final attrCount = state.tempProductInfo?.tempAttributes.length ?? 0;

          print('✅ Safe Selected ID: $safeSelectedId');
          print('✅ Temp attributes count: $attrCount');

          return Column(
            children: [
              const SizedBox(height: 20.0),
              const Align(
                alignment: Alignment.centerLeft,
                child: MyBackHeader(),
              ),
              Expanded(
                child: Padding(
                  padding: AppPadding.pageHorizontalPadding,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 10.0),
                        Padding(
                          padding: AppPadding.pageHorizontalPadding,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "Thêm sản phẩm".toUpperCase(),
                              style: AppTextStyle.montStyle.copyWith(
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                                color: AppColor.blackColor,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20.0),
                        MyTextField(
                          controller: _nameController,
                          label: "Nhập tên sản phẩm",
                          keyBoardType: TextInputType.text,
                          errorText: state.nameError,
                        ),
                        const SizedBox(height: 15.0),
                        MyDropdownButton(
                          label: "Chọn danh mục sản phẩm",
                          value: safeSelectedId,
                          items: (state.subCategories ?? [])
                              .map(
                                (cat) => DropdownMenuItem<int>(
                                  value: cat.id,
                                  child: Text(cat.name),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            bloc.add(CategoryEvent.parentChanged(value));
                          },
                        ),
                        const SizedBox(height: 15.0),
                        GestureDetector(
                          onTap: () {
                            final temp = context
                                .read<CategoryBloc>()
                                .state
                                .tempProductInfo;
                            if (temp == null || temp.categoryId == 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content:
                                        Text("Vui lòng chọn danh mục trước")),
                              );
                              return;
                            }
                            context.pushNamed(
                              'add-attribute-to-product-page',
                              extra: {
                                'tempInfo': temp,
                                'attributes': const [],
                              },
                            );
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                vertical: 14, horizontal: 12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(100),
                              border:
                                  Border.all(color: AppColor.greyBorderColor),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  attrCount > 0
                                      ? "Đã chọn $attrCount thuộc tính"
                                      : "Chọn thuộc tính cho sản phẩm",
                                  style: AppTextStyle.montStyle.copyWith(
                                    color: AppColor.blackColor.withOpacity(0.8),
                                  ),
                                ),
                                const Icon(Icons.chevron_right,
                                    color: AppColor.primaryColor),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 10.0,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            GestureDetector(
                                onTap: () {
                                  final state = context.read<CategoryBloc>().state;
                                  final temp = state.tempProductInfo;
                                  if (temp == null || temp.tempAttributes == null || temp.tempAttributes!.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                              "Bạn chưa chọn thuộc tính"),
                                        ),
                                    );
                                    return;
                                  }
                                  context.pushNamed(
                                    'add-product-variant-page',
                                    extra: temp,
                                  );
                                },
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.add_circle_outline,
                                      color: AppColor.primaryColor,
                                      size: AppValue.defaultFontSize,
                                    ),
                                    Text(
                                      "Tạo phân loại (nếu có)",
                                      style: AppTextStyle.montStyle.copyWith(
                                          fontSize: AppValue.defaultFontSize,
                                          fontWeight: FontWeight.normal,
                                          color: AppColor.primaryColor,
                                          decoration: TextDecoration.underline,
                                          decorationColor:
                                              AppColor.primaryColor),
                                    ),
                                  ],
                                ))
                          ],
                        ),
                        const SizedBox(height: 15.0),
                        MyTextField(
                          controller: _priceController,
                          label: "Nhập giá sản phẩm",
                          keyBoardType: TextInputType.number,
                        ),
                        const SizedBox(height: 15.0),
                        MyTextField(
                          controller: _amountController,
                          label: "Nhập số lượng sản phẩm",
                          keyBoardType: TextInputType.number,
                        ),
                        const SizedBox(height: 20.0),
                        MyTextField(
                          controller: _discountController,
                          label: "Nhập giảm giá sản phẩm",
                          keyBoardType: TextInputType.number,
                        ),
                        const SizedBox(height: 15.0),
                        MyTextField(
                          controller: _descController,
                          label: "Nhập mô tả sản phẩm",
                          keyBoardType: TextInputType.text,
                        ),
                        const SizedBox(height: 15.0),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GestureDetector(
                              onTap: () => context
                                  .read<CategoryBloc>()
                                  .add(const CategoryEvent.pickImage()),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.image_outlined,
                                    color: AppColor.primaryColor,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    "Thêm hình ảnh",
                                    style: AppTextStyle.montStyle.copyWith(
                                      color: AppColor.primaryColor,
                                      decoration: TextDecoration.underline,
                                      decorationColor: AppColor.primaryColor,
                                      fontSize: AppValue.defaultFontSize,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (state.tempProductInfo?.imageUrl != null &&
                                File(state.tempProductInfo!.imageUrl!)
                                    .existsSync())
                              AspectRatio(
                                aspectRatio: 1,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.file(
                                    File(state.tempProductInfo!.imageUrl!),
                                    height: 120,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error,
                                            stackTrace) =>
                                        const Icon(Icons.image_not_supported),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 20.0),
                        MyButton(
                          width: myScreen.width * 0.45,
                          label: "Tạo sản phẩm",
                          onTap: () {
                            bloc.add(CategoryEvent.saveTempInfo(
                              name: _nameController.text.trim(),
                              price: int.tryParse(_priceController.text) ?? 0,
                              amount: int.tryParse(_amountController.text) ?? 0,
                              discount:
                                  int.tryParse(_discountController.text) ?? 0,
                              description: _descController.text.trim(),
                              categoryId: selectedCategoryId ?? 0,
                              image: state.tempProductInfo?.imageUrl ?? "",
                            ));
                          },
                        ),
                        const SizedBox(height: 24.0),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
