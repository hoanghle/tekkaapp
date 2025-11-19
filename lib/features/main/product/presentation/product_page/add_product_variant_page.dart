import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/constants/ui_values.dart';
import '../../../../../models/product/product_temp_info.dart';
import '../../../../../widgets/my_app_bar.dart';
import '../../../../../widgets/my_button.dart';
import '../../../../../widgets/my_dropdown_button.dart';
import '../../bloc/product_bloc.dart';
import '../../bloc/variant_bloc.dart';

class AddProductVariantPage extends StatelessWidget {
  final ProductTempInfo tempInfo;

  const AddProductVariantPage({super.key, required this.tempInfo});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final bloc = VariantBloc();
        // Restore state from tempVariants if exists
        if (tempInfo.tempVariants.isNotEmpty) {
          print('Restoring ${tempInfo.tempVariants.length} temp variants');
          bloc.add(VariantEvent.restoreTempVariants(
            tempVariants: tempInfo.tempVariants,
            tempAttributes: tempInfo.tempAttributes,
          ));
        }
        return bloc;
      },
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
    final availableAttributes = tempInfo.tempAttributes;

    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: const MyAppBar(),
      resizeToAvoidBottomInset: true,
      body: BlocConsumer<VariantBloc, VariantState>(
        listener: (context, state) {
          if (state is VariantLoaded && state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage!)),
            );
          } else if (state is VariantSuccess) {
            context.read<ProductBloc>().add(
              ProductEvent.saveTempVariants(
                      variants: state.generatedVariants),
                );

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                    'Đã lưu ${state.generatedVariants.length} phân loại tạm thời'),
                backgroundColor: Colors.green,
              ),
            );

            Navigator.of(context).pop();
          } else if (state is VariantError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage)),
            );
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: AppPadding.pageHorizontalPadding,
                  child: Text("Tạo phân loại".toUpperCase(),
                      style: AppTextStyle.headerStyle),
                ),
                const SizedBox(height: 15),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: AppPadding.pageHorizontalPadding,
                    child: state is VariantLoaded
                        ? _buildAttributeSelection(
                            context,
                            availableAttributes,
                            state.attributeInputs,
                            state.attributeSlots,
                            state.attributeNames,
                            state.generatedVariants,
                          )
                        : _buildAttributeSelection(
                            context,
                            availableAttributes,
                            {},
                            {},
                            {},
                            [],
                          ),
                  ),
                ),

                // ===== FOOTER =====
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: state is VariantLoading
                      ? const Center(child: CircularProgressIndicator())
                      : state is VariantLoaded &&
                              state.generatedVariants.isNotEmpty
                          ? Center(
                              child: MyButton(
                                width: screen.width * 0.45,
                                label: "Hoàn tất",
                                onTap: () {
                                  final productId = tempInfo.productId ?? 0;
                                  context.read<VariantBloc>().add(
                                        VariantEvent.submitVariants(
                                            productId: productId),
                                      );
                                },
                              ),
                            )
                          : const SizedBox.shrink(),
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
    final Size screen = MediaQuery.of(context).size;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "CHỌN THUỘC TÍNH",
          style: AppTextStyle.montStyle.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        _buildAttributeDropdown(
          context: context,
          slot: 1,
          label: "Thuộc tính 1",
          availableAttributes: availableAttributes,
          attributeSlots: attributeSlots,
          attributeInputs: attributeInputs,
        ),
        const SizedBox(height: 16),
        _buildAttributeDropdown(
          context: context,
          slot: 2,
          label: "Thuộc tính 2 (tùy chọn)",
          availableAttributes: availableAttributes,
          attributeSlots: attributeSlots,
          attributeInputs: attributeInputs,
        ),
        const SizedBox(height: 24),
        if (attributeSlots.isNotEmpty)
          Center(
            child: MyButton(
              width: screen.width * 0.45,
              label: "Tạo phân loại",
              onTap: () {
                final productId = tempInfo.productId ?? 0;
                context.read<VariantBloc>().add(
                      VariantEvent.generateVariants(productId: productId),
                    );
              },
            ),
          ),
        const SizedBox(height: 24),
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
                    VariantEvent.selectAttribute(
                      attributeId: value,
                      attributeName: attr["name"] as String,
                      slot: slot,
                    ),
                  );
            }
          },
        ),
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
                        child: TextFormField(
                          initialValue: value.text ?? '',
                          decoration: InputDecoration(
                            labelText: "Giá trị ${index + 1}",
                            border: const OutlineInputBorder(),
                          ),
                          onChanged: (text) {
                            context.read<VariantBloc>().add(
                                  VariantEvent.updateAttributeValueText(
                                    attributeId: selectedAttrId,
                                    valueIndex: index,
                                    text: text,
                                  ),
                                );
                          },
                        ),
                      ),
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
                                    VariantEvent.updateAttributeValueImage(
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
                        icon:
                            const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () {
                          context.read<VariantBloc>().add(
                                VariantEvent.removeAttributeValue(
                                  attributeId: selectedAttrId,
                                  valueIndex: index,
                                ),
                              );
                        },
                      ),
                    ],
                  ),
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
                                    VariantEvent.updateAttributeValueImage(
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
                    VariantEvent.addAttributeValue(attributeId: selectedAttrId),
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
    final optionsDisplay =
        (variant.options ?? []).map((opt) => opt.value ?? '').join(' - ');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          initialValue: variant.price != null && variant.price! > 0 
                              ? variant.price.toString() 
                              : '',
                          decoration: const InputDecoration(
                            labelText: "Giá (VNĐ)",
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          onChanged: (value) {
                            final price = int.tryParse(value) ?? 0;
                            context.read<VariantBloc>().add(
                                  VariantEvent.updateVariantPrice(
                                    variantIndex: index,
                                    price: price,
                                  ),
                                );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          initialValue: variant.amount != null && variant.amount! > 0 
                              ? variant.amount.toString() 
                              : '',
                          decoration: const InputDecoration(
                            labelText: "Số lượng",
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          onChanged: (value) {
                            final amount = int.tryParse(value) ?? 0;
                            context.read<VariantBloc>().add(
                                  VariantEvent.updateVariantAmount(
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
