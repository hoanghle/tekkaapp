import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/ui_values.dart';
import '../../../../models/product/product_model.dart';
import '../../../../models/variants/variant_model.dart';
import '../../../../widgets/my_back_header.dart';
import '../../../../widgets/my_button.dart';
import '../bloc/category_bloc.dart';

class EditVariantPage extends StatefulWidget {
  final Product product;

  const EditVariantPage({super.key, required this.product});

  @override
  State<EditVariantPage> createState() => _EditVariantPageState();
}

class _EditVariantPageState extends State<EditVariantPage> {
  final Map<int, TextEditingController> _priceControllers = {};
  final Map<int, TextEditingController> _amountControllers = {};
  final Map<int, Map<int, TextEditingController>> _optionControllers =
      {};
  final Map<int, String?> _variantImages = {};
  final Map<int, File?> _variantImageFiles = {};

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    final variants = widget.product.variants ?? [];
    for (var variant in variants) {
      _priceControllers[variant.id] = TextEditingController(
        text: variant.price?.toString() ?? '',
      );
      _amountControllers[variant.id] = TextEditingController(
        text: variant.amount?.toString() ?? '',
      );
      _variantImages[variant.id] = variant.imageUrl;

      _optionControllers[variant.id] = {};
      final options = variant.options ?? [];
      for (int i = 0; i < options.length; i++) {
        _optionControllers[variant.id]![i] = TextEditingController(
          text: options[i].value ?? '',
        );
      }
    }
  }

  @override
  void dispose() {
    for (var controller in _priceControllers.values) {
      controller.dispose();
    }
    for (var controller in _amountControllers.values) {
      controller.dispose();
    }
    for (var optionMap in _optionControllers.values) {
      for (var controller in optionMap.values) {
        controller.dispose();
      }
    }
    super.dispose();
  }

  Future<void> _pickImage(int variantId) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _variantImageFiles[variantId] = File(image.path);
        _variantImages[variantId] = image.path;
      });
    }
  }

  String _getVariantName(Variant variant) {
    final options = variant.options ?? [];
    if (options.isEmpty) return 'Variant ${variant.id}';

    return options.map((opt) {
      final attrName = opt.attribute?.name ?? '';
      final value = opt.value ?? '';
      return '$attrName: $value';
    }).join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final Size screen = MediaQuery.of(context).size;
    final variants = widget.product.variants ?? [];

    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      body: SafeArea(
        child: BlocConsumer<CategoryBloc, CategoryState>(
          listener: (context, state) {
            if (state is Success) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.green,
                ),
              );
              context.pop();
            } else if (state is Error) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          builder: (context, state) {
            return Column(
              children: [
                _buildHeader(),
                const SizedBox(height: 20),
                _buildVariantList(variants),
                _buildSaveButton(context, state, screen),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: AppPadding.pageHorizontalPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          const MyBackHeader(),
          const SizedBox(height: 10),
          Text(
            "CHỈNH SỬA PHÂN LOẠI",
            style: AppTextStyle.montStyle.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            widget.product.name,
            style: AppTextStyle.montStyle.copyWith(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVariantList(List<Variant> variants) {
    return Expanded(
      child: variants.isEmpty
          ? const Center(child: Text('Sản phẩm chưa có phân loại'))
          : ListView.builder(
              padding: AppPadding.pageHorizontalPadding,
              itemCount: variants.length,
              itemBuilder: (context, index) {
                final variant = variants[index];
                return _buildVariantCard(variant);
              },
            ),
    );
  }

  Widget _buildVariantCard(Variant variant) {
    final variantName = _getVariantName(variant);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => _pickImage(variant.id),
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColor.primaryColor, width: 1),
                ),
                child: _buildImageContent(variant.id),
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
                          variantName,
                          style: AppTextStyle.montStyle.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        'SKU: ${variant.sku ?? "N/A"}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...((variant.options ?? []).asMap().entries.map((entry) {
                    final index = entry.key;
                    final option = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: TextField(
                        controller: _optionControllers[variant.id]![index]!,
                        decoration: InputDecoration(
                          labelText: option.attribute?.name ??
                              'Thuộc tính ${index + 1}',
                          border: const OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    );
                  })),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _priceControllers[variant.id]!,
                          decoration: const InputDecoration(
                            labelText: "Giá (VNĐ)",
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _amountControllers[variant.id]!,
                          decoration: const InputDecoration(
                            labelText: "Số lượng",
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          keyboardType: TextInputType.number,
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

  Widget _buildImageContent(int variantId) {
    if (_variantImageFiles[variantId] != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          _variantImageFiles[variantId]!,
          fit: BoxFit.cover,
        ),
      );
    } else if (_variantImages[variantId] != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          _variantImages[variantId]!,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(Icons.image),
        ),
      );
    } else {
      return const Icon(
        Icons.add_photo_alternate,
        size: 32,
        color: AppColor.primaryColor,
      );
    }
  }

  Widget _buildSaveButton(
      BuildContext context, CategoryState state, Size screen) {
    return Padding(
      padding: AppPadding.pageHorizontalPadding,
      child: Column(
        children: [
          const SizedBox(height: 16),
          MyButton(
            width: screen.width,
            label: state is Loading ? "Đang lưu..." : "Lưu thay đổi",
            onTap: state is Loading ? null : () => _saveChanges(context),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Future<void> _saveChanges(BuildContext context) async {
    final variants = widget.product.variants ?? [];
    final List<Map<String, dynamic>> variantsData = [];

    for (var variant in variants) {
      String? imageUrl = _variantImages[variant.id];

      if (_variantImageFiles[variant.id] != null) {
        final bloc = context.read<CategoryBloc>();
        bloc.add(CategoryEvent.uploadImage(_variantImageFiles[variant.id]!));

        await Future.delayed(const Duration(milliseconds: 500));
        final currentState = bloc.state;
        if (currentState.tempProductInfo?.imageUrl != null) {
          imageUrl = currentState.tempProductInfo!.imageUrl;
        }
      }

      final options = (variant.options ?? []).asMap().entries.map((entry) {
        final index = entry.key;
        final option = entry.value;
        final updatedValue = _optionControllers[variant.id]![index]!.text;

        return {
          "attribute_id": option.attributeId,
          "value": updatedValue.isNotEmpty ? updatedValue : option.value,
        };
      }).toList();
      final variantData = {
        "id": variant.id,
        "sku": variant.sku,
        "price":
            int.tryParse(_priceControllers[variant.id]!.text) ?? variant.price,
        "amount": int.tryParse(_amountControllers[variant.id]!.text) ??
            variant.amount,
        "image_url": imageUrl,
        "options": options,
      };
      variantsData.add(variantData);
    }
    context.read<CategoryBloc>().add(
          CategoryEvent.updateVariantsBulk(
            productId: widget.product.id,
            variants: variantsData,
          ),
        );
  }
}
