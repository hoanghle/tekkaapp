import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/constants/ui_values.dart';
import '../../../../../models/product/product_model.dart';
import '../../../../../models/variants/variant_model.dart';
import '../../../../../widgets/cart/confirm_dialog.dart';
import '../../../../../widgets/my_app_bar.dart';
import '../../../../../widgets/my_button.dart';
import '../../bloc/variant_bloc.dart';

class EditVariantPage extends StatelessWidget {
  final Product product;

  const EditVariantPage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => VariantBloc()
        ..add(VariantEvent.loadExistingVariants(variants: product.variants ?? [])),
      child: _EditVariantPageContent(product: product),
    );
  }
}

class _EditVariantPageContent extends StatelessWidget {
  final Product product;

  const _EditVariantPageContent({required this.product});

  Future<void> _pickImage(BuildContext context, int variantId) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null && context.mounted) {
      context.read<VariantBloc>().add(
        VariantEvent.updateExistingVariantImage(
          variantId: variantId,
          image: File(image.path),
        ),
      );
    }
  }

  Future<void> _handleBack(BuildContext context, bool hasChanges) async {
    if (hasChanges) {
      final shouldPop = await showConfirmDialog(
        context: context,
        title: 'XÁC NHẬN',
        message: 'Bạn có thay đổi chưa lưu. Bạn có chắc chắn muốn thoát?',
        confirmText: 'Thoát',
        cancelText: 'Ở lại',
      );
      if (shouldPop && context.mounted) {
        context.pop();
      }
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size screen = MediaQuery.of(context).size;

    return BlocConsumer<VariantBloc, VariantState>(
      listener: (context, state) {
        if (state is VariantEditLoaded && state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: Colors.red,
            ),
          );
        } else if (state is VariantSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.green,
            ),
          );
          context.pop();
        }
      },
      builder: (context, state) {
        final variants = state is VariantEditLoaded
            ? state.variants
            : state is VariantEditSaving
                ? state.variants
                : <Variant>[];

        final hasChanges = state is VariantEditLoaded 
            ? state.hasUnsavedChanges 
            : false;

        return Scaffold(
          backgroundColor: AppColor.whiteColor,
          appBar: AppBar(
            backgroundColor: AppColor.whiteColor,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColor.blackColor),
              onPressed: () => _handleBack(context, hasChanges),
            ),
            title: Text(
              "Chỉnh sửa phân loại",
              style: AppTextStyle.montStyle.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColor.blackColor,
              ),
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 20),
                _buildVariantList(context, variants),
                _buildSaveButton(context, state, screen),
              ],
            ),
          ),
        );
      },
    );
  }
  Widget _buildVariantList(BuildContext context, List<Variant> variants) {
    return Expanded(
      child: variants.isEmpty
          ? const Center(child: Text('Sản phẩm chưa có phân loại'))
          : ListView.builder(
              padding: AppPadding.pageHorizontalPadding,
              itemCount: variants.length,
              itemBuilder: (context, index) {
                final variant = variants[index];
                return _buildVariantCard(context, variant);
              },
            ),
    );
  }

  Widget _buildVariantCard(BuildContext context, Variant variant) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => _pickImage(context, variant.id),
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColor.primaryColor, width: 1),
                ),
                child: _buildImageContent(variant),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SKU: ${variant.sku ?? "N/A"}',
                    style: AppTextStyle.montStyle.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...((variant.options ?? []).asMap().entries.map((entry) {
                    final index = entry.key;
                    final option = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      // child: TextField(
                      //   key: ValueKey('variant_${variant.id}_option_$index'),
                      //   decoration: InputDecoration(
                      //     labelText: option.attribute?.name ??
                      //         'Thuộc tính ${index + 1}',
                      //     border: const OutlineInputBorder(),
                      //     isDense: true,
                      //   ),
                      //   controller: TextEditingController.fromValue(
                      //     TextEditingValue(
                      //       text: option.value ?? '',
                      //       selection: TextSelection.collapsed(
                      //         offset: (option.value ?? '').length,
                      //       ),
                      //     ),
                      //   ),
                      //   onChanged: (value) {
                      //     context.read<VariantBloc>().add(
                      //       VariantEvent.updateExistingVariantOption(
                      //         variantId: variant.id,
                      //         optionIndex: index,
                      //         value: value,
                      //       ),
                      //     );
                      //   },
                      // ),
                    );
                  })),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: ValueKey('variant_${variant.id}_price'),
                          decoration: const InputDecoration(
                            labelText: "Giá (VNĐ)",
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          keyboardType: TextInputType.number,
                          controller: TextEditingController.fromValue(
                            TextEditingValue(
                              text: variant.price?.toString() ?? '',
                              selection: TextSelection.collapsed(
                                offset: (variant.price?.toString() ?? '').length,
                              ),
                            ),
                          ),
                          onChanged: (value) {
                            final price = int.tryParse(value) ?? 0;
                            context.read<VariantBloc>().add(
                              VariantEvent.updateExistingVariantPrice(
                                variantId: variant.id,
                                price: price,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          key: ValueKey('variant_${variant.id}_amount'),
                          decoration: const InputDecoration(
                            labelText: "Số lượng",
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          keyboardType: TextInputType.number,
                          controller: TextEditingController.fromValue(
                            TextEditingValue(
                              text: variant.amount?.toString() ?? '',
                              selection: TextSelection.collapsed(
                                offset: (variant.amount?.toString() ?? '').length,
                              ),
                            ),
                          ),
                          onChanged: (value) {
                            final amount = int.tryParse(value) ?? 0;
                            context.read<VariantBloc>().add(
                              VariantEvent.updateExistingVariantAmount(
                                variantId: variant.id,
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

  Widget _buildImageContent(Variant variant) {
    if (variant.imageUrl != null && variant.imageUrl!.isNotEmpty) {
      // Check if it's a local file path or network URL
      if (variant.imageUrl!.startsWith('/') || variant.imageUrl!.startsWith('file://')) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            File(variant.imageUrl!),
            fit: BoxFit.cover,
          ),
        );
      } else {
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            variant.imageUrl!,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Icon(Icons.image),
          ),
        );
      }
    } else {
      return const Icon(
        Icons.add_photo_alternate,
        size: 32,
        color: AppColor.primaryColor,
      );
    }
  }

  Widget _buildSaveButton(
      BuildContext context, VariantState state, Size screen) {
    final isLoading = state is VariantEditSaving;
    
    return Padding(
      padding: AppPadding.pageHorizontalPadding,
      child: Column(
        children: [
          const SizedBox(height: 16),
          MyButton(
            width: screen.width,
            label: isLoading ? "Đang lưu..." : "Lưu thay đổi",
            onTap: isLoading
                ? null
                : () {
                    context.read<VariantBloc>().add(
                      VariantEvent.saveExistingVariants(
                        productId: product.id,
                      ),
                    );
                  },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

}
