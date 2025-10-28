import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/ui_values.dart';
import '../../../models/product/product_temp_info.dart';
import '../../../widgets/my_back_header.dart';
import '../../../widgets/my_button.dart';
import '../../../widgets/my_dropdown_button.dart';
import 'bloc/category_bloc.dart';
import 'bloc/variant_bloc.dart';
import 'bloc/variant_event.dart';
import 'bloc/variant_state.dart';

class AddProductVariantPage extends StatelessWidget {
  final ProductTempInfo tempInfo;

  const AddProductVariantPage({super.key, required this.tempInfo});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => VariantBloc(),
      child: _AddProductVariantPageContent(tempInfo: tempInfo),
    );
  }
}

class _AddProductVariantPageContent extends StatelessWidget {
  final ProductTempInfo tempInfo;

  const _AddProductVariantPageContent({required this.tempInfo});

  @override
  Widget build(BuildContext context) {
    final Size screen = MediaQuery.of(context).size;
    final availableAttributes = tempInfo.tempAttributes ?? [];
    
    print('🔍 AddProductVariantPage - ProductId: ${tempInfo.productId}');
    print('🔍 AddProductVariantPage - TempInfo: $tempInfo');

    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      resizeToAvoidBottomInset: true,
      body: BlocConsumer<VariantBloc, VariantState>(
        listener: (context, state) {
          state.maybeWhen(
            orElse: () {},
            loaded: (_, __, ___, ____, errorMessage) {
              if (errorMessage != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(errorMessage)),
                );
              }
            },
            success: (_, __, ___, generatedVariants, message) {
              // Lưu variants tạm vào CategoryBloc
              context.read<CategoryBloc>().add(
                CategoryEvent.saveTempVariants(variants: generatedVariants),
              );
              
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Đã lưu ${generatedVariants.length} phân loại tạm thời'),
                  backgroundColor: Colors.green,
                ),
              );
              
              // Quay về CreateProductPage
              Navigator.of(context).pop();
            },
            error: (_, __, ___, ____, errorMessage) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(errorMessage)),
              );
            },
          );
        },
        builder: (context, state) {
          return SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: AppPadding.pageHorizontalPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      const MyBackHeader(backToRoute: 'create-product-page'),
                      const SizedBox(height: 10),
                      Padding(
                        padding: AppPadding.pageHorizontalPadding,
                        child: Text(
                          "Tạo phân loại".toUpperCase(),
                          style: AppTextStyle.montStyle.copyWith(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 15),

                // Content
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: AppPadding.pageHorizontalPadding,
                    child: state.maybeWhen(
                      orElse: () => _buildAttributeSelection(
                        context,
                        availableAttributes,
                        {},
                        {},
                        {},
                        [],
                      ),
                      loaded: (attributeInputs, attributeSlots, attributeNames,
                          generatedVariants, _) {
                        return _buildAttributeSelection(
                          context,
                          availableAttributes,
                          attributeInputs,
                          attributeSlots,
                          attributeNames,
                          generatedVariants,
                        );
                      },
                    ),
                  ),
                ),

                // Bottom Button
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: state.maybeWhen(
                    orElse: () => const SizedBox.shrink(),
                    loaded: (_, __, ___, generatedVariants, ____) {
                      if (generatedVariants.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return MyButton(
                        width: screen.width * 0.45,
                        label: "Hoàn tất",
                        onTap: () {
                          final productId = tempInfo.productId ?? 0;
                          print('🚀 Submitting variants with productId: $productId');
                          print('🚀 TempInfo: ${tempInfo.toString()}');
                          context.read<VariantBloc>().add(
                                SubmitVariants(productId),
                              );
                        },
                      );
                    },
                    loading: (_, __, ___, ____) {
                      return const Center(child: CircularProgressIndicator());
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAttributeSelection(
    BuildContext context,
    List<Map<String, dynamic>> availableAttributes,
    Map<int, List<dynamic>> attributeInputs,
    Map<int, int> attributeSlots,
    Map<int, String> attributeNames,
    List<dynamic> generatedVariants,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section 1: Chọn Attributes
        Text(
          "CHỌN THUỘC TÍNH",
          style: AppTextStyle.montStyle.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),

        // Attribute 1
        _buildAttributeDropdown(
          context: context,
          slot: 1,
          label: "Thuộc tính 1",
          availableAttributes: availableAttributes,
          attributeSlots: attributeSlots,
          attributeInputs: attributeInputs,
        ),

        const SizedBox(height: 16),

        // Attribute 2 (Optional)
        _buildAttributeDropdown(
          context: context,
          slot: 2,
          label: "Thuộc tính 2 (tùy chọn)",
          availableAttributes: availableAttributes,
          attributeSlots: attributeSlots,
          attributeInputs: attributeInputs,
        ),

        const SizedBox(height: 24),

        // Button Generate
        if (attributeSlots.isNotEmpty)
          Center(
            child: MyButton(
              label: "Tạo phân loại",
              onTap: () {
                final productId = tempInfo.productId ?? 0;
                print('🎯 Generating variants with productId: $productId');
                context.read<VariantBloc>().add(
                      GenerateVariants(productId),
                    );
              },
            ),
          ),

        const SizedBox(height: 24),

        // Section 2: Generated Variants
        if (generatedVariants.isNotEmpty) ...[
          const Divider(),
          const SizedBox(height: 16),
          Text(
            "DANH SÁCH PHÂN LOẠI (${generatedVariants.length})",
            style: AppTextStyle.montStyle.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...generatedVariants.asMap().entries.map((entry) {
            final index = entry.key;
            final variant = entry.value;
            return _buildVariantCard(context, variant, index);
          }),
        ],
      ],
    );
  }

  Widget _buildAttributeDropdown({
    required BuildContext context,
    required int slot,
    required String label,
    required List<Map<String, dynamic>> availableAttributes,
    required Map<int, int> attributeSlots,
    required Map<int, List<dynamic>> attributeInputs,
  }) {
    final selectedAttrId = attributeSlots[slot];
    final selectedAttrInputs =
        selectedAttrId != null ? attributeInputs[selectedAttrId] ?? [] : [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MyDropdownButton<int>(
          label: label,
          value: selectedAttrId,
          items: availableAttributes.map((attr) {
            final id = attr["attribute_id"] as int;
            final name = attr["name"] as String;
            return DropdownMenuItem<int>(
              value: id,
              child: Text(name),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              // Kiểm tra xem attribute này đã được chọn ở slot khác chưa
              final otherSlot = slot == 1 ? 2 : 1;
              if (attributeSlots[otherSlot] == value) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Thuộc tính này đã được chọn rồi!'),
                  ),
                );
                return;
              }

              final attr = availableAttributes.firstWhere(
                (a) => a["attribute_id"] == value,
              );
              context.read<VariantBloc>().add(
                    SelectAttribute(
                      attributeId: value,
                      attributeName: attr["name"] as String,
                      slot: slot,
                    ),
                  );
            }
          },
        ),

        // Show value inputs if attribute is selected
        if (selectedAttrId != null) ...[
          const SizedBox(height: 12),
          ...selectedAttrInputs.asMap().entries.map((entry) {
            final index = entry.key;
            final value = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            labelText: "Giá trị ${index + 1}",
                            border: const OutlineInputBorder(),
                          ),
                          onChanged: (text) {
                            context.read<VariantBloc>().add(
                                  UpdateAttributeValueText(
                                    attributeId: selectedAttrId,
                                    valueIndex: index,
                                    text: text,
                                  ),
                                );
                          },
                        ),
                      ),
                      // Chỉ hiện nút chọn ảnh cho attribute slot 1
                      if (slot == 1) ...[
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.add_photo_alternate,
                              color: AppColor.primaryColor),
                          onPressed: () async {
                            final picker = ImagePicker();
                            final image = await picker.pickImage(
                                source: ImageSource.gallery);
                            if (image != null) {
                              context.read<VariantBloc>().add(
                                    UpdateAttributeValueImage(
                                      attributeId: selectedAttrId,
                                      valueIndex: index,
                                      image: File(image.path),
                                    ),
                                  );
                            }
                          },
                        ),
                      ],
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () {
                          context.read<VariantBloc>().add(
                                RemoveAttributeValue(
                                  attributeId: selectedAttrId,
                                  valueIndex: index,
                                ),
                              );
                        },
                      ),
                    ],
                  ),
                  // Hiển thị ảnh preview nếu có (chỉ cho slot 1)
                  if (slot == 1 && value.image != null) ...[
                    const SizedBox(height: 8),
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            value.image!,
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          right: 0,
                          top: 0,
                          child: IconButton(
                            icon: const Icon(Icons.close,
                                color: Colors.red, size: 20),
                            onPressed: () {
                              context.read<VariantBloc>().add(
                                    UpdateAttributeValueImage(
                                      attributeId: selectedAttrId,
                                      valueIndex: index,
                                      image: null,
                                    ),
                                  );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            );
          }),
          TextButton.icon(
            onPressed: () {
              context.read<VariantBloc>().add(
                    AddAttributeValue(selectedAttrId),
                  );
            },
            icon: const Icon(Icons.add_circle_outline),
            label: const Text("Thêm giá trị"),
          ),
        ],
      ],
    );
  }

  Widget _buildVariantCard(BuildContext context, dynamic variant, int index) {
    final optionsDisplay = (variant.options ?? [])
        .map((opt) => opt.value ?? '')
        .join(' - ');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image preview (nếu có)
            if (variant.imageUrl != null && variant.imageUrl!.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(variant.imageUrl!),
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
            ],
            
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          optionsDisplay,
                          style: AppTextStyle.montStyle.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        "SKU: ${variant.sku ?? ''}",
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Price and Amount
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: const InputDecoration(
                            labelText: "Giá (VNĐ)",
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          onChanged: (value) {
                            final price = int.tryParse(value) ?? 0;
                            context.read<VariantBloc>().add(
                                  UpdateVariantPrice(
                                    variantIndex: index,
                                    price: price,
                                  ),
                                );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          decoration: const InputDecoration(
                            labelText: "Số lượng",
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          onChanged: (value) {
                            final amount = int.tryParse(value) ?? 0;
                            context.read<VariantBloc>().add(
                                  UpdateVariantAmount(
                                    variantIndex: index,
                                    amount: amount,
                                  ),
                                );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
