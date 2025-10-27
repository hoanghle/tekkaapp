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
    final temp = bloc.state.tempProductInfo;
    if (temp != null && temp.name.isNotEmpty) {
      _nameController.text = temp.name;
      _priceController.text = temp.price > 0 ? temp.price.toString() : '';
      _amountController.text = temp.amount > 0 ? temp.amount.toString() : '';
      _discountController.text = temp.discount > 0 ? temp.discount.toString() : '';
      _descController.text = temp.description;
    }
  }


  @override
  Widget build(BuildContext context) {
    final Size myScreen = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      body: BlocConsumer<CategoryBloc, CategoryState>(
        listener: (context, state) {
          if (state is Error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
          if (state.tempProductInfo != null &&
              state.tempProductInfo!.name.isNotEmpty) {
            context.pushNamed(
              'add-attribute-to-product-page',
              extra: {
                "tempInfo": state.tempProductInfo!,
                "attributes": const [], // khởi tạo tạm
              },
            );
          }
        },
        builder: (context, state) {
          final bloc = context.read<CategoryBloc>();
          final categories = state.categories ?? [];
          final subCats = state.subCategories ?? [];
          final selectedCategoryId =
              state.tempProductInfo?.categoryId ?? state.selectedParentId;
          final validCategoryIds = subCats.map((c) => c.id).toList();
          final safeSelectedId = validCategoryIds.contains(selectedCategoryId)
              ? selectedCategoryId
              : null;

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
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppColor.blackColor,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 32.0),
                        MyTextField(
                          controller: _nameController,
                          label: "Nhập tên sản phẩm",
                          keyBoardType: TextInputType.text,
                          errorText: state.nameError,
                        ),
                        const SizedBox(height: 20.0),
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
                        const SizedBox(height: 20.0),
                        MyTextField(
                          controller: _priceController,
                          label: "Nhập giá sản phẩm",
                          keyBoardType: TextInputType.number,
                        ),
                        const SizedBox(height: 20.0),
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
                        const SizedBox(height: 20.0),
                        MyTextField(
                          controller: _descController,
                          label: "Nhập mô tả sản phẩm",
                          keyBoardType: TextInputType.text,
                        ),
                        const SizedBox(height: 20.0),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GestureDetector(
                              onTap: () => context.read<CategoryBloc>().add(const CategoryEvent.pickImage()),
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
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),

                            if (state.tempProductInfo?.imageUrl != null &&
                                File(state.tempProductInfo!.imageUrl!).existsSync())
                              AspectRatio(
                                aspectRatio: 1,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.file(
                                    File(state.tempProductInfo!.imageUrl!),
                                    height: 120,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) =>
                                    const Icon(Icons.image_not_supported),
                                  ),
                                ),
                              ),
                          ],
                        ),

                        const SizedBox(height: 32.0),
                        MyButton(
                          width: myScreen.width * 0.45,
                          label: "Tiếp theo",
                          onTap: () {
                            bloc.add(CategoryEvent.saveTempInfo(
                              name: _nameController.text.trim(),
                              price: int.tryParse(_priceController.text) ?? 0,
                              amount:
                              int.tryParse(_amountController.text) ?? 0,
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
