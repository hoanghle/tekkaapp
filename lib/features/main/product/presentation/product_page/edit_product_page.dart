import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/widgets/my_area_text_field.dart';
import '../../../../../core/constants/ui_values.dart';
import '../../../../../models/product/product_model.dart';
import '../../../../../models/product/product_temp_info.dart';
import '../../../../../widgets/my_app_bar.dart';
import '../../../../../widgets/my_back_header.dart';
import '../../../../../widgets/my_button.dart';
import '../../../../../widgets/my_dropdown_button.dart';
import '../../../../../widgets/my_text_field.dart';
import '../../bloc/product_bloc.dart';
import 'edit_product_variant_page.dart';

class EditProductPage extends StatefulWidget {
  final int productId;

  const EditProductPage({Key? key, required this.productId}) : super(key: key);

  @override
  State<EditProductPage> createState() => _EditProductPageState();
}

class _EditProductPageState extends State<EditProductPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  final ValueNotifier<int?> _selectedCategoryId = ValueNotifier<int?>(null);

  List<dynamic> _cachedSubCategories = [];
  Product? _cachedProduct;
  bool _isInitialLoad = true;

  @override
  void initState() {
    super.initState();
    _loadProductData();
  }

  void _loadProductData() async {
    final bloc = context.read<ProductBloc>();
    bloc.add(const ProductEvent.getAllCategories());
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      bloc.add(ProductEvent.getProductById(widget.productId));
    }
  }

  void _reloadProduct() {
    if (mounted) {
      context.read<ProductBloc>().add(
            ProductEvent.getProductById(widget.productId),
          );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _amountController.dispose();
    _discountController.dispose();
    _descController.dispose();
    _selectedCategoryId.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size myScreen = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: const MyAppBar(),
      body: BlocConsumer<ProductBloc, ProductState>(
        listener: (context, state) {
          state.maybeWhen(
            orElse: () {},
            loadedCategories: (categories, parentCategories, subCats,
                selectedParentId, selectedChildId, products, tempProductInfo) {
              _cachedSubCategories = subCats;
            },
            productDetail: (product, specs, tempProductInfo, relatedProducts) {
              _cachedProduct = product;
              if (_isInitialLoad) {
                _nameController.text = product.name;
                _priceController.text = product.price.toString();
                _amountController.text = product.amount.toString();
                _discountController.text = product.discount.toString();
                _descController.text = product.description ?? '';
                _selectedCategoryId.value = product.categoryId;
                _isInitialLoad = false;
              }
            },
            error: (message, tempProductInfo) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(message),
                  backgroundColor: Colors.red,
                ),
              );
            },
            success: (message, tempProductInfo, products) {
              if (message.contains("Cập nhật")) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(message),
                    backgroundColor: Colors.green,
                    duration: const Duration(seconds: 2),
                  ),
                );

                Future.delayed(const Duration(seconds: 1), () {
                  if (context.mounted) {
                    context.pop();
                  }
                });
              }
            },
          );
        },
        builder: (context, state) {
          final bloc = context.read<ProductBloc>();

          final subCategories = state.subCategories ?? _cachedSubCategories;

          final currentProduct = state.whenOrNull(
                productDetail:
                    (product, specs, tempProductInfo, relatedProducts) =>
                        product,
              ) ??
              _cachedProduct;

          return ValueListenableBuilder<int?>(
            valueListenable: _selectedCategoryId,
            builder: (context, selectedCategoryId, child) {
              final validCategoryIds = subCategories.map((c) => c.id).toList();
              final safeSelectedId =
                  validCategoryIds.contains(selectedCategoryId)
                      ? selectedCategoryId
                      : null;

              final attrCount = currentProduct?.attributes?.length ?? 0;

              final isLoading = state is Loading || currentProduct == null;

              if (isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              return Column(
                children: [
                  Expanded(
                    child: Padding(
                      padding: AppPadding.pageHorizontalPadding,
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "CHỈNH SỬA SẢN PHẨM",
                                style: AppTextStyle.headerStyle.copyWith(
                                  color: AppColor.blackColor,
                                ),
                              ),
                            ),
                            const SizedBox(height: 15.0),
                            MyTextField(
                              controller: _nameController,
                              label: "Nhập tên sản phẩm",
                              keyBoardType: TextInputType.text,
                            ),
                            const SizedBox(height: 15.0),
                            MyDropdownButton(
                              label: "Chọn danh mục sản phẩm",
                              value: safeSelectedId,
                              items: subCategories
                                  .map(
                                    (cat) => DropdownMenuItem<int>(
                                      value: cat.id,
                                      child: Text(cat.name),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                _selectedCategoryId.value = value;
                              },
                            ),
                            const SizedBox(height: 15.0),
                            GestureDetector(
                              onTap: () {
                                if (currentProduct?.categoryId == null ||
                                    currentProduct!.categoryId == 0) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text(
                                            "Vui lòng chọn danh mục trước")),
                                  );
                                  return;
                                }

                                context
                                    .pushNamed(
                                  'edit-attribute-to-product-page',
                                  extra: currentProduct,
                                )
                                    .then((_) {
                                  _reloadProduct();
                                });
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
                            const SizedBox(height: 10.0),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                GestureDetector(
                                    onTap: () {
                                      if (currentProduct == null) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                                "Không tìm thấy thông tin sản phẩm"),
                                          ),
                                        );
                                        return;
                                      }
                                      List<Map<String, dynamic>> tempAttributes = [];
                                      
                                      print('🔍 EDIT PAGE: currentProduct.variants = ${currentProduct.variants}');
                                      
                                      if (currentProduct.variants != null && currentProduct.variants!.isNotEmpty) {
                                        final Map<int, String> attrMap = {};
                                        for (var variant in currentProduct.variants!) {
                                          print('🔍 EDIT PAGE: variant.options = ${variant.options}');
                                          if (variant.options != null) {
                                            for (var option in variant.options!) {
                                              if (option.attributeId != null && option.attribute?.name != null) {
                                                attrMap[option.attributeId!] = option.attribute!.name!;
                                                print('🔍 EDIT PAGE: Added attrId ${option.attributeId} = ${option.attribute!.name}');
                                              }
                                            }
                                          }
                                        }
                                        tempAttributes = attrMap.entries
                                            .map((e) => {
                                                  'attribute_id': e.key,
                                                  'name': e.value,
                                                })
                                            .toList();
                                      } else if (currentProduct.attributes != null && currentProduct.attributes!.isNotEmpty) {
                                        // Fallback to product.attributes if no variants
                                        tempAttributes = currentProduct.attributes!
                                            .map((attr) => {
                                                  'attribute_id': attr.attributeId ?? 0,
                                                  'name': attr.attribute?.name ?? '',
                                                })
                                            .toList();
                                      }
                                      
                                      print('🔍 EDIT PAGE: Final tempAttributes = $tempAttributes');
                                      
                                      final tempInfo = ProductTempInfo(
                                        productId: currentProduct.id,
                                        name: currentProduct.name ?? '',
                                        price: currentProduct.price ?? 0,
                                        amount: currentProduct.amount ?? 0,
                                        discount: currentProduct.discount ?? 0,
                                        description: currentProduct.description ?? '',
                                        categoryId: currentProduct.categoryId ?? 0,
                                        imageUrl: currentProduct.imageUrl ?? '',
                                        tempAttributes: tempAttributes,
                                        tempVariants: currentProduct.variants ?? [],
                                      );

                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => EditProductVariantPage(
                                            tempInfo: tempInfo,
                                            productId: currentProduct.id,
                                          ),
                                        ),
                                      ).then((_) {
                                        _reloadProduct();
                                      });
                                    },
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.add_circle_outline,
                                          color: AppColor.primaryColor,
                                          size: AppValue.defaultFontSize,
                                        ),
                                        Text(
                                          "Sửa phân loại",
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
                                        "Thay đổi hình ảnh",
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
                                    state.tempProductInfo!.imageUrl!
                                        .isNotEmpty &&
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
                                        errorBuilder:
                                            (context, error, stackTrace) =>
                                                const Icon(
                                                    Icons.image_not_supported),
                                      ),
                                    ),
                                  )
                                else if (currentProduct?.imageUrl != null &&
                                    currentProduct!.imageUrl!.isNotEmpty)
                                  AspectRatio(
                                    aspectRatio: 1,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.network(
                                        currentProduct!.imageUrl!,
                                        height: 120,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          height: 120,
                                          color: AppColor.secondaryColor,
                                          child: const Icon(
                                              Icons.image_not_supported),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 20.0),
                            MyButton(
                              width: myScreen.width * 0.45,
                              label: "Cập nhật",
                              onTap: () {
                                final imageUrl =
                                    state.tempProductInfo?.imageUrl ??
                                        currentProduct?.imageUrl ??
                                        "";

                                bloc.add(ProductEvent.updateProduct(
                                  id: widget.productId,
                                  name: _nameController.text.trim(),
                                  price:
                                      int.tryParse(_priceController.text) ?? 0,
                                  amount:
                                      int.tryParse(_amountController.text) ?? 0,
                                  discount:
                                      int.tryParse(_discountController.text) ??
                                          0,
                                  description: _descController.text.trim(),
                                  categoryId: selectedCategoryId ??
                                      currentProduct?.categoryId ??
                                      0,
                                  image: imageUrl,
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
          );
        },
      ),
    );
  }
}
