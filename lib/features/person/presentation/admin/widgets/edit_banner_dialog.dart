import 'dart:io';
import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/models/banner/banner_model.dart';
import 'package:tekka_flutter_project/models/category/category_model.dart';
import 'package:tekka_flutter_project/models/product/product_model.dart';
import 'package:tekka_flutter_project/widgets/banner_image_picker.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_dropdown_button.dart';
import 'package:tekka_flutter_project/widgets/my_text_field.dart';

class EditBannerDialog extends StatefulWidget {
  final BannerModel banner;
  final List<Category> categories;
  final Future<Product?> Function() onSelectProduct;
  final void Function({
    required int id,
    required String title,
    File? imageFile,
    required String type,
    String? linkValue,
    required int displayOrder,
  }) onUpdateBanner;

  const EditBannerDialog({
    super.key,
    required this.banner,
    required this.categories,
    required this.onSelectProduct,
    required this.onUpdateBanner,
  });

  @override
  State<EditBannerDialog> createState() => _EditBannerDialogState();
}

class _EditBannerDialogState extends State<EditBannerDialog> {
  late TextEditingController titleController;
  late TextEditingController linkValueController;
  
  late String selectedType;
  File? selectedImage;
  Product? selectedProduct;
  int? selectedCategoryId;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.banner.title);
    linkValueController = TextEditingController(text: widget.banner.linkValue ?? '');
    selectedType = widget.banner.type;
    selectedCategoryId = widget.banner.type == 'category' && widget.banner.linkValue != null 
        ? int.tryParse(widget.banner.linkValue!) 
        : null;
  }

  @override
  void dispose() {
    titleController.dispose();
    linkValueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Dialog(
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
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.8,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 16),
                    BannerImagePicker(
                      imageUrl: selectedImage?.path ?? widget.banner.imageUrl,
                      onImageSelected: (file) {
                        setState(() {
                          selectedImage = file;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Sửa banner".toUpperCase(),
                      style: AppTextStyle.headerStyle,
                    ),
                    const SizedBox(height: 16),
                    MyTextField(
                      controller: titleController,
                      label: "Tiêu đề",
                    ),
                    const SizedBox(height: 16),
                    MyDropdownButton<String>(
                      label: "Loại banner",
                      value: selectedType,
                      isReadOnly: true,
                      items: const [
                        DropdownMenuItem(value: 'none', child: Text('Không')),
                        DropdownMenuItem(value: 'product', child: Text('Sản phẩm')),
                        DropdownMenuItem(value: 'category', child: Text('Danh mục')),
                        DropdownMenuItem(value: 'product_search', child: Text('Tìm kiếm nhóm sản phẩm')),
                      ],
                      onChanged: (value) {},
                    ),
                    const SizedBox(height: 16),
                    if (selectedType == 'product')
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  selectedProduct != null
                                      ? 'Đã chọn: ${selectedProduct!.name}'
                                      : 'Chưa chọn sản phẩm',
                                  style: AppTextStyle.contentStyle.copyWith(
                                    color: selectedProduct != null
                                        ? AppColor.primaryColor
                                        : AppColor.greyContentColor,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              SizedBox(
                                width: 100,
                                child: MyButton(
                                  label: "Chọn",
                                  onTap: () async {
                                    final product = await widget.onSelectProduct();
                                    if (product != null) {
                                      setState(() {
                                        selectedProduct = product;
                                        linkValueController.text = product.id.toString();
                                      });
                                    }
                                  },
                                  height: 40,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    if (selectedType == 'category')
                      Column(
                        children: [
                          MyDropdownButton<int>(
                            label: "Chọn danh mục",
                            value: selectedCategoryId,
                            items: widget.categories.map((cat) {
                              return DropdownMenuItem<int>(
                                value: cat.id,
                                child: Text(cat.name),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                selectedCategoryId = value;
                                linkValueController.text = value.toString();
                              });
                            },
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    if (selectedType == 'product_search')
                      Column(
                        children: [
                          MyTextField(
                            controller: linkValueController,
                            label: "Từ khóa tìm kiếm",
                            hintText: "VD: áo thun, giày...",
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: MyButton(
                            label: "Hủy",
                            buttonColor: AppColor.alertColor,
                            onTap: () {
                              Navigator.of(context).pop();
                            },
                          ),
                        ),
                        const SizedBox(width: 24.0),
                        Expanded(
                          child: MyButton(
                            label: "Lưu",
                            onTap: () async {
                              setState(() => isLoading = true);
                              
                              widget.onUpdateBanner(
                                id: widget.banner.id,
                                title: titleController.text,
                                imageFile: selectedImage,
                                type: selectedType,
                                linkValue: linkValueController.text.isEmpty 
                                    ? null 
                                    : linkValueController.text,
                                displayOrder: widget.banner.displayOrder,
                              );
                              await Future.delayed(const Duration(milliseconds: 500));
                              
                              if (context.mounted) {
                                setState(() => isLoading = false);
                                Navigator.of(context).pop();
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16.0),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (isLoading)
          Container(
            color: Colors.black54,
            child: const Center(
              child: CircularProgressIndicator(
                color: AppColor.primaryColor,
              ),
            ),
          ),
      ],
    );
  }
}
