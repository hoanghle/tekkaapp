import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tekka_flutter_project/widgets/my_area_text_field.dart';

import '../../../../../core/constants/ui_values.dart';
import '../../../../../models/product/product_temp_info.dart';
import '../../../../../models/variant_option/product_variant_temp_model.dart';
import '../../../../../models/variant_option/variant_option_temp_model.dart';
import '../../../../../widgets/my_app_bar.dart';
import '../../../../../widgets/my_button.dart';
import '../../../../../widgets/my_dropdown_button.dart';
import '../../../../../widgets/my_text_field.dart';
import '../../bloc/product_bloc.dart';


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
    final bloc = context.read<ProductBloc>();

    bloc.add(const ProductEvent.getAllCategories());

    final temp = bloc.state.tempProductInfo;
    if (temp != null && temp.name.isNotEmpty) {
      _nameController.text = temp.name;
      _priceController.text = temp.price > 0 ? temp.price.toString() : '';
      _amountController.text = temp.amount > 0 ? temp.amount.toString() : '';
      _discountController.text =
          temp.discount > 0 ? temp.discount.toString() : '';
      _descController.text = temp.description;

      if (temp.imageUrl.isNotEmpty) {
        print(
            'Debug - File exists in initState: ${File(temp.imageUrl!).existsSync()}');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size myScreen = MediaQuery.of(context).size;

    final imagePath =
        context.read<ProductBloc>().state.tempProductInfo?.imageUrl;
    print('Debug - Image path in build: $imagePath');
    if (imagePath != null && imagePath.isNotEmpty) {
      print('Debug - File exists: ${File(imagePath).existsSync()}');
    }

    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: const MyAppBar(),
      body: BlocConsumer<ProductBloc, ProductState>(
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
            success: (message, tempProductInfo, products) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(message),
                  backgroundColor: Colors.green,
                  duration: const Duration(seconds: 2),
                ),
              );
              if (tempProductInfo?.productId != null &&
                  tempProductInfo!.tempVariants.isEmpty) {
                context.pushNamed(
                  'add-product-variant-page',
                  extra: tempProductInfo,
                );
              } else {
                Future.delayed(const Duration(seconds: 1), () {
                  if (context.mounted && Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  } else {
                    context.go('/');
                  }
                });
              }
            },
          );
        },
        builder: (context, state) {
          final bloc = context.read<ProductBloc>();
          final categories = state.categories ?? [];
          final subCats = state.subCategories ?? [];
          final selectedCategoryId =
              state.tempProductInfo?.categoryId ?? state.selectedParentId;
          final validCategoryIds = subCats.map((c) => c.id).toList();
          final safeSelectedId = validCategoryIds.contains(selectedCategoryId)
              ? selectedCategoryId
              : null;
          final attrCount = state.tempProductInfo?.tempAttributes.length ?? 0;

          return Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: AppPadding.pageHorizontalPadding,
                    child: Text("Thêm sản phẩm".toUpperCase(), style: AppTextStyle.headerStyle),
                  ),
                  Expanded(
                    child: Padding(
                      padding: AppPadding.pageHorizontalPadding,
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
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
                                      child: Text(
                                        cat.name,
                                        style: AppTextStyle.contentStyle,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                bloc.add(ProductEvent.parentChanged(value));
                              },
                            ),
                            if (state.categoryError != null)
                              Padding(
                                padding:
                                    const EdgeInsets.only(left: 12, top: 4),
                                child: Text(
                                  state.categoryError!,
                                  style: const TextStyle(
                                    color: Colors.red,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            const SizedBox(height: 15.0),
                            GestureDetector(
                              onTap: () {
                                final currentState = context.read<ProductBloc>().state;
                                final temp = currentState.tempProductInfo;
                                final categoryId = temp?.categoryId ?? currentState.selectedParentId ?? 0;
                                
                                print('Navigate to add attributes: categoryId = $categoryId');
                                print('tempProductInfo.categoryId = ${temp?.categoryId}');
                                print('selectedParentId = ${currentState.selectedParentId}');
                                
                                if (categoryId == 0) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text(
                                            "Vui lòng chọn danh mục trước")),
                                  );
                                  return;
                                }
                                
                                // Create or update tempInfo with correct categoryId
                                final updatedTemp = (temp ?? const ProductTempInfo()).copyWith(
                                  categoryId: categoryId,
                                );
                                
                                context.pushNamed(
                                  'add-attribute-to-product-page',
                                  extra: {
                                    'tempInfo': updatedTemp,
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
                                  border: Border.all(
                                      color: AppColor.greyBorderColor),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      attrCount > 0
                                          ? "Đã chọn $attrCount thuộc tính"
                                          : "Chọn thuộc tính cho sản phẩm",
                                      style: AppTextStyle.montStyle.copyWith(
                                        color: AppColor.blackColor
                                            .withOpacity(0.8),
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
                                      final state =
                                          context.read<ProductBloc>().state;
                                      final temp = state.tempProductInfo;
                                      if (temp == null ||
                                          temp.tempAttributes.isEmpty) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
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
                                          style: AppTextStyle.montStyle
                                              .copyWith(
                                                  fontSize:
                                                      AppValue.defaultFontSize,
                                                  fontWeight: FontWeight.normal,
                                                  color: AppColor.primaryColor,
                                                  decoration:
                                                      TextDecoration.underline,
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
                              errorText: state.priceError,
                            ),
                            const SizedBox(height: 15.0),
                            MyTextField(
                              controller: _amountController,
                              label: "Nhập số lượng sản phẩm",
                              keyBoardType: TextInputType.number,
                              errorText: state.amountError,
                            ),
                            const SizedBox(height: 20.0),
                            MyTextField(
                              controller: _discountController,
                              label: "Nhập % giảm giá sản phẩm",
                              keyBoardType: TextInputType.number,
                              errorText: state.discountError,
                            ),
                            const SizedBox(height: 15.0),
                            MyAreaTextField(
                              controller: _descController,
                              label: "Nhập mô tả sản phẩm",
                              maxLines: 5,
                            ),
                            const SizedBox(height: 15.0),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                GestureDetector(
                                  onTap: () => context
                                      .read<ProductBloc>()
                                      .add(const ProductEvent.pickImage()),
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
                                          decorationColor:
                                              AppColor.primaryColor,
                                          fontSize: AppValue.defaultFontSize,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                                if (state.tempProductInfo?.imageUrl != null &&
                                    File(state.tempProductInfo!.imageUrl)
                                        .existsSync())
                                  AspectRatio(
                                    aspectRatio: 1,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.file(
                                        File(state.tempProductInfo!.imageUrl),
                                        height: 120,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) =>
                                                const Icon(
                                                    Icons.image_not_supported),
                                      ),
                                    ),
                                  ),
                                if (state.imageError != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(
                                      state.imageError!,
                                      style: const TextStyle(
                                        color: Colors.red,
                                        fontSize: 12,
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
                                final tempInfo = ProductTempInfo(
                                  name: _nameController.text.trim(),
                                  price:
                                      int.tryParse(_priceController.text) ?? 0,
                                  amount:
                                      int.tryParse(_amountController.text) ?? 0,
                                  discount:
                                      int.tryParse(_discountController.text) ??
                                          0,
                                  description: _descController.text.trim(),
                                  categoryId: selectedCategoryId ?? 0,
                                  imageUrl:
                                      state.tempProductInfo?.imageUrl ?? "",
                                  tempAttributes:
                                      state.tempProductInfo?.tempAttributes ??
                                          [],
                                  tempVariants:
                                      state.tempProductInfo?.tempVariants ?? [],
                                );

                                final hasVariants =
                                    tempInfo.tempVariants.isNotEmpty;

                                if (hasVariants) {
                                  print(
                                      'Creating product with variants (${tempInfo.tempVariants.length} variants)');

                                  final variantTemps =
                                      tempInfo.tempVariants.map((v) {
                                    return ProductVariantTemp(
                                      productId: 0,
                                      sku: v.sku ?? '',
                                      price: v.price ?? 0,
                                      amount: v.amount ?? 0,
                                      imageUrl: v.imageUrl,
                                      options: (v.options ?? []).map((opt) {
                                        return VariantOptionTemp(
                                          attributeId: opt.attributeId ?? 0,
                                          value: opt.value ?? '',
                                        );
                                      }).toList(),
                                    );
                                  }).toList();

                                  bloc.add(ProductEvent
                                      .createFullProductWithVariants(
                                    tempInfo: tempInfo,
                                    attributes: tempInfo.tempAttributes,
                                    variants: variantTemps,
                                  ));
                                } else {
                                  print('Creating product without variants');
                                  bloc.add(ProductEvent.createProduct(
                                    name: tempInfo.name,
                                    price: tempInfo.price,
                                    amount: tempInfo.amount,
                                    discount: tempInfo.discount,
                                    description: tempInfo.description,
                                    categoryId: tempInfo.categoryId,
                                    image: tempInfo.imageUrl,
                                    attributes: tempInfo.tempAttributes,
                                  ));
                                }
                              },
                            ),
                            const SizedBox(height: 24.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (state is Loading)
                Container(
                  color: Colors.black.withOpacity(0.5),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          state.message ?? 'Đang xử lý...',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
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
