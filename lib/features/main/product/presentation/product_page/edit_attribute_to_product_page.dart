import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/widgets/my_area_text_field.dart';
import '../../../../../core/constants/ui_values.dart';
import '../../../../../models/attribute/attribute_model.dart';
import '../../../../../models/product/product_model.dart';
import '../../../../../widgets/my_app_bar.dart';
import '../../../../../widgets/my_button.dart';
import '../../../../../widgets/my_select_button.dart';
import '../../bloc/product_bloc.dart';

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
    final bloc = context.read<ProductBloc>();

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
        ProductEvent.getAttributesByCategory(widget.product.categoryId ?? 0));

    await Future.delayed(const Duration(milliseconds: 500));

    if (selectedIds.isNotEmpty) {
      for (var id in selectedIds) {
        bloc.add(ProductEvent.attributeToggled(id));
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
      appBar: const MyAppBar(),
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: BlocBuilder<ProductBloc, ProductState>(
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
                  Text (
                    "CHỉnh sửa thuộc tính".toUpperCase(),
                    style: AppTextStyle.headerStyle.copyWith(
                    ),
                  ),
                  const SizedBox(height: 10),

                  if (state is! LoadedAttributes)
                    const Expanded(
                      child: Center(child: CircularProgressIndicator(
                        color: AppColor.primaryColor,
                      )),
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
                                        context.read<ProductBloc>().add(
                                              ProductEvent.attributeToggled(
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
                                    MyAreaTextField(
                                      controller: _controllers[attr.id],
                                      label: "Nhập giá trị cho ${attr.name}",
                                      maxLines: 5,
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
                          final bloc = context.read<ProductBloc>();
                          bloc.add(ProductEvent.updateProductAttributes(
                            productId: widget.product.id,
                            attributes: attributesData,
                          ));

                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (_) => const Center(
                                child: CircularProgressIndicator(
                                  color: AppColor.primaryColor,
                                )),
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
