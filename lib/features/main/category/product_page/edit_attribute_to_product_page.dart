import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/ui_values.dart';
import '../../../../models/attribute/attribute_model.dart';
import '../../../../models/product/product_model.dart';
import '../../../../widgets/my_back_header.dart';
import '../../../../widgets/my_button.dart';
import '../../../../widgets/my_select_button.dart';
import '../../../../widgets/my_text_field.dart';
import '../bloc/category_bloc.dart';

class EditAttributeToProductPage extends StatefulWidget {
  final Product product;

  const EditAttributeToProductPage({super.key, required this.product});

  @override
  State<EditAttributeToProductPage> createState() =>
      _EditAttributeToProductPageState();
}

class _EditAttributeToProductPageState
    extends State<EditAttributeToProductPage> {
  final Map<int, TextEditingController> _controllers = {};
  List<int> lockedAttributeIds = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    final bloc = context.read<CategoryBloc>();

    if (widget.product.attributes != null) {
      for (var attr in widget.product.attributes!) {
        final attrId = attr.attributeId ?? 0;
        final value = attr.value ?? '';
        _controllers[attrId] = TextEditingController(text: value);
      }
    } else {
      print('PPProduct has no attributes');
    }
    if (widget.product.variants != null &&
        widget.product.variants!.isNotEmpty) {
      Set<int> usedAttributeIds = {};
      for (var variant in widget.product.variants!) {
        if (variant.options != null) {
          for (var option in variant.options!) {
            usedAttributeIds.add(option.attributeId ?? 0);
          }
        }
      }
      lockedAttributeIds = usedAttributeIds.toList();
    }
    final selectedIds =
        widget.product.attributes?.map((a) => a.attributeId ?? 0).toList() ??
            [];
    bloc.add(
        CategoryEvent.getAttributesByCategory(widget.product.categoryId ?? 0));

    await Future.delayed(const Duration(milliseconds: 500));

    if (selectedIds.isNotEmpty) {
      for (var id in selectedIds) {
        bloc.add(CategoryEvent.attributeToggled(id));
        await Future.delayed(const Duration(milliseconds: 50));
      }
    }
    await Future.delayed(const Duration(milliseconds: 100));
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
      body: SafeArea(
        child: BlocBuilder<CategoryBloc, CategoryState>(
          builder: (context, state) {
            List<Attribute> allAttributes = [];
            List<int> selectedIds = [];

            if (state is LoadedAttributes) {
              allAttributes = state.attributes;
              selectedIds = state.selectedAttributeIds;
            }

            return Padding(
              padding: AppPadding.pageHorizontalPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: MyBackHeader(),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: AppPadding.pageHorizontalPadding,
                    child: Text(
                      "chỉnh sửa thông số kỹ thuật".toUpperCase(),
                      style: AppTextStyle.montStyle.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (state is! LoadedAttributes)
                    const Expanded(
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: AppPadding.pageHorizontalPadding,
                        child: Column(
                          children: allAttributes.map((attr) {
                            if (!_controllers.containsKey(attr.id)) {
                              _controllers[attr.id] = TextEditingController();
                            } else {}
                            final isSelected = selectedIds.contains(attr.id);
                            final isLocked =
                                lockedAttributeIds.contains(attr.id);
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Opacity(
                                    opacity: isLocked ? 0.5 : 1.0,
                                    child: MySelectButton(
                                      label: attr.name,
                                      isSelected: isSelected,
                                      onTap: () {
                                        if (isLocked) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                  "Không thể bỏ chọn thuộc tính đang được sử dụng trong phân loại"),
                                              backgroundColor: Colors.orange,
                                            ),
                                          );
                                          return;
                                        }
                                        context.read<CategoryBloc>().add(
                                              CategoryEvent.attributeToggled(
                                                  attr.id),
                                            );
                                      },
                                    ),
                                  ),
                                  if (isLocked)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          top: 4, left: 4),
                                      child: Text(
                                        "Đang dùng để tạo phân loại sản phẩm",
                                        style: AppTextStyle.montStyle.copyWith(
                                          fontSize: 12,
                                          color: Colors.orange,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ),
                                  const SizedBox(height: 8),
                                  if (isSelected)
                                    MyTextField(
                                      controller: _controllers[attr.id],
                                      label: "Nhập giá trị cho ${attr.name}",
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
                        label: "Cập nhật",
                        onTap: () async {
                          final attributesData = _controllers.entries
                              .where((e) =>
                                  selectedIds.contains(e.key) &&
                                  e.value.text.trim().isNotEmpty)
                              .map((e) {
                            final attr =
                                allAttributes.firstWhere((a) => a.id == e.key);
                            return {
                              "attribute_id": e.key,
                              "value": e.value.text.trim(),
                            };
                          }).toList();

                          if (attributesData.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      "Vui lòng nhập ít nhất một thuộc tính hợp lệ!")),
                            );
                            return;
                          }
                          final bloc = context.read<CategoryBloc>();
                          bloc.add(CategoryEvent.updateProductAttributes(
                            productId: widget.product.id,
                            attributes: attributesData,
                          ));

                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (_) => const Center(
                                child: CircularProgressIndicator()),
                          );
                          await Future.delayed(const Duration(seconds: 1));
                          if (context.mounted) {
                            Navigator.pop(context);
                            context.pop();
                          }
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
    );
  }
}
