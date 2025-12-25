import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/widgets/my_area_text_field.dart';

import '../../../../../core/constants/ui_values.dart';
import '../../../../../models/attribute/attribute_model.dart';
import '../../../../../models/product/product_temp_info.dart';
import '../../../../../widgets/cart/confirm_dialog.dart';
import '../../../../../widgets/my_app_bar.dart';
import '../../../../../widgets/my_button.dart';
import '../../../../../widgets/my_select_button.dart';
import '../../bloc/product_bloc.dart';

class AddAttributeToProductPage extends StatefulWidget {
  final ProductTempInfo? tempInfo;
  final List<Map<String, dynamic>> attributes;

  const AddAttributeToProductPage(
      {super.key, required this.tempInfo, required this.attributes});
  @override
  State<AddAttributeToProductPage> createState() =>
      _AddAttributeToProductPageState();
}

class _AddAttributeToProductPageState extends State<AddAttributeToProductPage> {
  final Map<int, TextEditingController> _controllers = {};
  
  @override
  void initState() {
    super.initState();
    
    if (widget.tempInfo?.tempAttributes != null) {
      for (var attr in widget.tempInfo!.tempAttributes) {
        final attrId = attr['attribute_id'] as int;
        final value = attr['value'] as String? ?? '';
        _controllers[attrId] = TextEditingController(text: value);
      }
    }
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final categoryId = widget.tempInfo?.categoryId ?? 0;
      context
          .read<ProductBloc>()
          .add(ProductEvent.getAttributesByCategory(categoryId));
    });
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size screen = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      resizeToAvoidBottomInset: false,
      appBar: const MyAppBar(),
      body: SafeArea(
        child: BlocListener<ProductBloc, ProductState>(
          listener: (context, state) async {
            if (state is ConfirmAttributeDeselect) {
              final confirmed = await showConfirmDialog(
                context: context,
                title: 'XÁC NHẬN BỎ CHỌN',
                message: 'Thuộc tính này đang được dùng để tạo ${state.variantsCount} phân loại. Nếu bỏ chọn, các phân loại sẽ bị xóa khi lưu thay đổi.',
                confirmText: 'Tiếp tục',
                cancelText: 'Hủy',
              );
              if (confirmed && context.mounted) {
                context.read<ProductBloc>().add(
                  ProductEvent.confirmDeselectAttribute(state.attributeId),
                );
              } else if (context.mounted) {
                context.read<ProductBloc>().emit(
                  ProductState.loadedAttributes(
                    state.attributes,
                    selectedAttributeIds: state.selectedAttributeIds,
                    tempProductInfo: state.tempProductInfo,
                    tempAttributes: state.tempAttributes,
                    categories: state.categories,
                    parentCategories: state.parentCategories,
                    subCategories: state.subCategories,
                    products: state.products,
                  ),
                );
              }
            }
          },
          child: BlocBuilder<ProductBloc, ProductState>(
            builder: (context, state) {
              if (state is Loading) {
                return const Center(child: CircularProgressIndicator(
                  color: AppColor.primaryColor,
                ));
              }
              List<Attribute> attributes = [];
              List<int> selectedIds = [];
              if (state is LoadedAttributes) {
                attributes = state.attributes;
                selectedIds = state.selectedAttributeIds;
              } else if (state is ConfirmAttributeDeselect) {
                attributes = state.attributes;
                selectedIds = state.selectedAttributeIds;
              }
              return Padding(
                padding: AppPadding.pageHorizontalPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Thêm thông số kỹ thuật".toUpperCase(),
                      style: AppTextStyle.headerStyle,
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          children: attributes.map((attr) {
                            if (!_controllers.containsKey(attr.id)) {
                              _controllers[attr.id] = TextEditingController();
                            }
                            final isSelected = selectedIds.contains(attr.id);
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  MySelectButton(
                                    label: attr.name,
                                    isSelected: isSelected,
                                    onTap: () {
                                      context.read<ProductBloc>().add(
                                          ProductEvent.attributeToggled(
                                              attr.id));
                                    },
                                  ),
                                  const SizedBox(height: 8),
                                  if (isSelected)
                                    MyAreaTextField(
                                      controller: _controllers[attr.id],
                                      label: "Nhập giá trị cho ${attr.name}",
                                      maxLines: 3,
                                    ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 20),
                      child: Center(
                        child: MyButton(
                          width: screen.width * 0.45,
                          label: "Hoàn tất",
                          onTap: () {
                            final bloc = context.read<ProductBloc>();
                            final state = bloc.state;
                            List<int> selectedIds = [];
                            if (state is LoadedAttributes) {
                              selectedIds = state.selectedAttributeIds;
                            }
                            final attributesData = _controllers.entries
                                .where((e) =>
                                    selectedIds.contains(e.key) &&
                                    e.value.text.trim().isNotEmpty)
                                .map((e) {
                              final attr =
                                  attributes.firstWhere((a) => a.id == e.key);
                              return {
                                "attribute_id": e.key,
                                "name": attr.name,
                                "value": e.value.text.trim(),
                              };
                            }).toList();

                            if (attributes.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text(
                                        "Vui lòng nhập ít nhất một thuộc tính hợp lệ!")),
                              );
                              return;
                            }
                            bloc.add(ProductEvent.saveSelectedAttributes(
                                attributesData));
                            context.pop();
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
