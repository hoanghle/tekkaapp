import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/constants/ui_values.dart';
import '../../../../../models/product/product_temp_info.dart';
import '../../../../../widgets/my_app_bar.dart';
import '../../../../../widgets/my_button.dart';
import '../../../../../widgets/my_dropdown_button.dart';
import '../../../../../widgets/input_dialog.dart';
import '../../bloc/variant_bloc.dart';

class EditProductVariantPage extends StatelessWidget {
  final ProductTempInfo tempInfo;
  final int productId;

  const EditProductVariantPage({
    super.key,
    required this.tempInfo,
    required this.productId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final bloc = VariantBloc();
        if (tempInfo.tempVariants.isNotEmpty) {
          bloc.add(VariantEvent.restoreTempVariants(
            tempVariants: tempInfo.tempVariants,
            tempAttributes: tempInfo.tempAttributes,
          ));
        }
        return bloc;
      },
      child: _EditProductVariantPageContent(
        tempInfo: tempInfo,
        productId: productId,
      ),
    );
  }
}

class _EditProductVariantPageContent extends StatelessWidget {
  final ProductTempInfo tempInfo;
  final int productId;

  const _EditProductVariantPageContent({
    required this.tempInfo,
    required this.productId,
  });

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
          if (state is VariantLoading) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Row(
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                    SizedBox(width: 12),
                    Text('Đang cập nhật...'),
                  ],
                ),
                duration: Duration(hours: 1),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          }
          
          if (state is VariantLoaded && state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage!)),
            );
          }
          if (state is VariantSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
            Navigator.pop(context, true);
          }
        },
        builder: (context, state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SafeArea(
                child: Padding(
                  padding: AppPadding.pageHorizontalPadding,
                  child: Text("Sửa phân loại".toUpperCase(),
                      style: AppTextStyle.headerStyle),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: AppPadding.pageHorizontalPadding,
                      child: (state is VariantLoaded || state is VariantLoading)
                          ? _buildAttributeSelection(
                              context,
                              availableAttributes,
                              state is VariantLoaded ? state.attributeInputs : (state as VariantLoading).attributeInputs,
                              state is VariantLoaded ? state.attributeSlots : (state as VariantLoading).attributeSlots,
                              state is VariantLoaded ? state.attributeNames : (state as VariantLoading).attributeNames,
                              state is VariantLoaded ? state.generatedVariants : (state as VariantLoading).generatedVariants,
                              state is VariantLoaded ? state.showVariantList : false,
                            )
                          : _buildAttributeSelection(
                              context,
                              availableAttributes,
                              {},
                              {},
                              {},
                              [],
                              false,
                            ),
                    ),
                  ),
                  if ((state is VariantLoaded || state is VariantLoading) &&
                      ((state is VariantLoaded && state.generatedVariants.isNotEmpty && state.showVariantList) ||
                       (state is VariantLoading && state.generatedVariants.isNotEmpty)))
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          MyButton(
                            width: screen.width * 0.4,
                            label: "Quay lại",
                            onTap: state is VariantLoading ? null : () {
                              context.read<VariantBloc>().add(
                                    const VariantEvent.toggleVariantList(show: false),
                                  );
                            },
                          ),
                          MyButton(
                            width: screen.width * 0.4,
                            label: "Cập nhật",
                            onTap: state is VariantLoading ? null : () {
                              context.read<VariantBloc>().add(
                                    VariantEvent.saveExistingVariants(
                                        productId: productId),
                                  );
                            },
                          ),
                        ],
                      ),
                    ),
              ],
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
    bool showVariantList,
  ) {
    final Size screen = MediaQuery.of(context).size;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Cập nhật phân loại đang có",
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
        if (!showVariantList)
          Center(
            child: MyButton(
              width: screen.width * 0.45,
              label: "Tiếp theo",
              onTap: () {
                context.read<VariantBloc>().add(
                      const VariantEvent.toggleVariantList(show: true),
                    );
              },
            ),
          ),
        if (showVariantList && generatedVariants.isNotEmpty) ...[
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

  Future<String?> _showAddValueDialog(BuildContext context) async {
    return showInputDialog(
      context: context,
      title: 'THÊM GIÁ TRỊ MỚI',
      label: 'Giá trị',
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

    final attributeName = availableAttributes
        .firstWhere(
          (attr) => attr["attribute_id"] == selectedAttrId,
          orElse: () => {"name": ""},
        )["name"] as String;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (selectedAttrId != null) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  "Thuộc tính: $attributeName",
                  style: AppTextStyle.montStyle.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColor.primaryColor,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: () async {
                  final result = await _showAddValueDialog(context);
                  if (result != null && result.isNotEmpty) {
                    context.read<VariantBloc>().add(
                          VariantEvent.addAttributeValue(attributeId: selectedAttrId),
                        );
                    await Future.delayed(const Duration(milliseconds: 50));
                    final bloc = context.read<VariantBloc>();
                    final state = bloc.state;
                    if (state is VariantLoaded) {
                      final values = state.attributeInputs[selectedAttrId];
                      if (values != null && values.isNotEmpty) {
                        bloc.add(
                          VariantEvent.updateAttributeValueText(
                            attributeId: selectedAttrId,
                            valueIndex: values.length - 1,
                            text: result,
                          ),
                        );
                      }
                    }
                  }
                },
                icon: const Icon(Icons.add_circle_outline, size: 16),
                label: const Text("Thêm"),
                style: TextButton.styleFrom(
                  foregroundColor: AppColor.primaryColor,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        if (selectedAttrId != null) ...[
          const SizedBox(height: 12),
          ...selectedAttrInputs.asMap().entries.map((entry) {
            final index = entry.key;
            final value = entry.value;
            
            return Padding(
              key: ValueKey('attr_${selectedAttrId}_value_$index'),
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _AttributeValueField(
                          attributeId: selectedAttrId,
                          valueIndex: index,
                          initialValue: value.text ?? '',
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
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
                ],
              ),
            );
          }),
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
            GestureDetector(
              onTap: () async {
                final picker = ImagePicker();
                final image = await picker.pickImage(source: ImageSource.gallery);
                if (image != null) {
                  context.read<VariantBloc>().add(
                    VariantEvent.updateVariantImage(
                      variantIndex: index,
                      image: File(image.path),
                    ),
                  );
                }
              },
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColor.primaryColor, width: 1),
                ),
                child: variant.imageUrl != null && variant.imageUrl!.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: _buildVariantImage(variant.imageUrl!),
                      )
                    : const Icon(
                        Icons.add_photo_alternate,
                        size: 32,
                        color: AppColor.primaryColor,
                      ),
              ),
            ),
            const SizedBox(width: 12),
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
                        style: AppTextStyle.montStyle.copyWith(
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

  Widget _buildVariantImage(String imageUrl) {
    if (imageUrl.startsWith('/') ||
        imageUrl.startsWith('file://') || 
        (!imageUrl.startsWith('http') && File(imageUrl).existsSync())) {
      return Image.file(
        File(imageUrl),
        width: 80,
        height: 80,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          width: 80,
          height: 80,
          color: Colors.grey[200],
          child: const Icon(Icons.image),
        ),
      );
    } else {
      return Image.network(
        imageUrl,
        width: 80,
        height: 80,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          width: 80,
          height: 80,
          color: Colors.grey[200],
          child: const Icon(Icons.image),
        ),
      );
    }
  }
}

class _AttributeValueField extends StatefulWidget {
  final int attributeId;
  final int valueIndex;
  final String initialValue;

  const _AttributeValueField({
    required this.attributeId,
    required this.valueIndex,
    required this.initialValue,
  });

  @override
  State<_AttributeValueField> createState() => _AttributeValueFieldState();
}

class _AttributeValueFieldState extends State<_AttributeValueField> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void didUpdateWidget(_AttributeValueField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue &&
        _controller.text != widget.initialValue) {
      _controller.text = widget.initialValue;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _controller,
      decoration: InputDecoration(
        labelText: "Giá trị ${widget.valueIndex + 1}",
        border: const OutlineInputBorder(),
      ),
      onChanged: (text) {
        context.read<VariantBloc>().add(
              VariantEvent.updateAttributeValueText(
                attributeId: widget.attributeId,
                valueIndex: widget.valueIndex,
                text: text,
              ),
            );
      },
    );
  }
}
