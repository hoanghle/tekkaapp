import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/ui_values.dart';
import '../../../models/attribute/attribute_model.dart';
import '../../../models/product/product_temp_info.dart';
import '../../../widgets/my_back_header.dart';
import '../../../widgets/my_button.dart';
import '../../../widgets/my_select_button.dart';
import '../../../widgets/my_text_field.dart';
import 'bloc/category_bloc.dart';

class AddAttributeToProductPage extends StatefulWidget {
  final ProductTempInfo? tempInfo;
  final List<Map<String, dynamic>> attributes;

  const AddAttributeToProductPage({super.key, required this.tempInfo, required this.attributes});
  @override
  State<AddAttributeToProductPage> createState() =>
      _AddAttributeToProductPageState();
}

class _AddAttributeToProductPageState extends State<AddAttributeToProductPage> {
  final Map<int, TextEditingController> _controllers = {};
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final categoryId = widget.tempInfo?.categoryId ?? 0;
      context
          .read<CategoryBloc>()
          .add(CategoryEvent.getAttributesByCategory(categoryId));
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
      body: SafeArea(
        child: BlocListener<CategoryBloc, CategoryState>(
          listener: (context, state) {
            // if (state is Success) {
            //   ScaffoldMessenger.of(context).showSnackBar(
            //     SnackBar(content: Text(state.message)),
            //   );
            //   context.goNamed('product-page');
            // } else if (state is Error) {
            //   ScaffoldMessenger.of(context).showSnackBar(
            //     SnackBar(content: Text(state.message)),
            //   );
            // }
          },
          child: BlocBuilder<CategoryBloc, CategoryState>(
            builder: (context, state) {
              if (state is Loading) {
                return const Center(child: CircularProgressIndicator());
              }
              List<Attribute> attributes = [];
              List<int> selectedIds = [];
              if (state is LoadedAttributes) {
                attributes = state.attributes;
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
                      child: MyBackHeader(backToRoute: 'create-product-page'),
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: AppPadding.pageHorizontalPadding,
                      child: Text(
                        "THÊM THÔNG SỐ KỸ THUẬT",
                        style: AppTextStyle.montStyle.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: AppPadding.pageHorizontalPadding,
                        child: Column(
                          children: attributes.map((attr) {
                            _controllers.putIfAbsent(
                                attr.id, () => TextEditingController());
                            final isSelected = selectedIds.contains(attr.id);
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  MySelectButton(
                                    label: attr.name,
                                    isSelected: isSelected,
                                    onTap: () {
                                      context.read<CategoryBloc>().add(
                                          CategoryEvent.attributeToggled(
                                              attr.id));
                                    },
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
                          label: "Hoàn tất",
                          onTap: () {
                            final bloc = context.read<CategoryBloc>();
                            final temp = widget.tempInfo!;
                            final state = bloc.state;
                            List<int> selectedIds = [];
                            if (state is LoadedAttributes) {
                              selectedIds = state.selectedAttributeIds;
                            }
                            final attributes = _controllers.entries
                                .where((e) =>
                            selectedIds.contains(e.key) && e.value.text.trim().isNotEmpty)
                                .map((e) => {
                              "attribute_id": e.key,
                              "value": e.value.text.trim(),
                            })
                                .toList();

                            if (attributes.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text("Vui lòng nhập ít nhất một thuộc tính hợp lệ!")),
                              );
                              return;
                            }
                            print("🟢 AddAttributeToProductPage - Submit tapped");
                            print("tempInfo: ${widget.tempInfo}");
                            print("attributes: $attributes");

                            context.pushNamed(
                              'add-variant-to-product-page',
                              extra: {
                                'bloc': context.read<CategoryBloc>(), // ✅ gửi bloc sang
                                'tempInfo': temp,
                                'attributes': attributes,
                              },
                            );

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
