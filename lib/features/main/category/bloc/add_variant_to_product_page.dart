import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/ui_values.dart';
import '../../../../models/product/product_temp_info.dart';
import '../../../../widgets/my_back_header.dart';
import '../../../../widgets/my_button.dart';
import '../../../../widgets/my_dropdown_button.dart';
import '../../../../widgets/my_text_field.dart';
import 'category_bloc.dart';

class AddVariantToProductPage extends StatefulWidget {
  final ProductTempInfo tempInfo;
  final List<Map<String, dynamic>> attributes;

  const AddVariantToProductPage({
    super.key,
    required this.tempInfo,
    required this.attributes,
  });

  @override
  State<AddVariantToProductPage> createState() =>
      _AddVariantToProductPageState();
}

class _AddVariantToProductPageState extends State<AddVariantToProductPage> {
  final TextEditingController _skuController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _attr1ValuesController = TextEditingController();
  final TextEditingController _attr2ValuesController = TextEditingController();

  int? _selectedAttr1;
  int? _selectedAttr2;

  @override
  void dispose() {
    _skuController.dispose();
    _priceController.dispose();
    _amountController.dispose();
    _attr1ValuesController.dispose();
    _attr2ValuesController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    print('=== THÔNG TIN KIỂM TRA ===');
    print('1. Thông tin sản phẩm: ${widget.tempInfo}');
    print('2. Các attribute truyền sang: ${widget.attributes}');
  }

  @override
  Widget build(BuildContext context) {
    final Size screen = MediaQuery.of(context).size;
    final bloc = context.read<CategoryBloc>();

    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      body: SafeArea(
        child: BlocConsumer<CategoryBloc, CategoryState>(
          listener: (context, state) {
            if (state is Success) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.message)));
              context.goNamed('product-page');
            } else if (state is Error) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            final variantTemps = state.variantTemps;

            return Padding(
              padding: AppPadding.pageHorizontalPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  const MyBackHeader(),
                  const SizedBox(height: 10),
                  Text(
                    "THÊM BIẾN THỂ SẢN PHẨM",
                    style: AppTextStyle.montStyle.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),

                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          MyTextField(
                            controller: _skuController,
                            label: "SKU (tiền tố)",
                          ),
                          const SizedBox(height: 12),
                          MyTextField(
                            controller: _priceController,
                            label: "Giá (VNĐ)",
                            keyBoardType: TextInputType.number,
                          ),
                          const SizedBox(height: 12),
                          MyTextField(
                            controller: _amountController,
                            label: "Số lượng",
                            keyBoardType: TextInputType.number,
                          ),
                          const SizedBox(height: 24),

                          // 🔹 Dropdown chọn thuộc tính 1
                          MyDropdownButton<int>(
                            label: "Thuộc tính chính 1",
                            value: _selectedAttr1,
                            items: widget.attributes.map((attr) {
                              final id = attr['id'] ?? attr['attribute_id'];
                              final name = attr['name'] ?? "Không rõ";
                              return DropdownMenuItem<int>(
                                value: id is int ? id : int.tryParse(id.toString()),
                                child: Text(name),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedAttr1 = value;
                                if (_selectedAttr2 == _selectedAttr1) {
                                  _selectedAttr2 = null;
                                }
                              });
                            },
                          ),
                          const SizedBox(height: 12),

                          // 🔹 Nhập giá trị cho thuộc tính 1
                          MyTextField(
                            controller: _attr1ValuesController,
                            label: "Giá trị cho thuộc tính 1 (phân cách bởi dấu ,)",
                          ),
                          const SizedBox(height: 24),

                          // 🔹 Dropdown chọn thuộc tính 2 (tùy chọn)
                          MyDropdownButton<int>(
                            label: "Thuộc tính chính 2 (tuỳ chọn)",
                            value: _selectedAttr2,
                            items: widget.attributes
                                .where((attr) =>
                            (attr['id'] ?? attr['attribute_id']) !=
                                _selectedAttr1)
                                .map((attr) {
                              final id = attr['id'] ?? attr['attribute_id'];
                              final name = attr['name'] ?? "Không rõ";
                              return DropdownMenuItem<int>(
                                value: id is int
                                    ? id
                                    : int.tryParse(id.toString()),
                                child: Text(name),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedAttr2 = value;
                              });
                            },
                          ),
                          const SizedBox(height: 12),

                          // 🔹 Nhập giá trị cho thuộc tính 2
                          MyTextField(
                            controller: _attr2ValuesController,
                            label:
                            "Giá trị cho thuộc tính 2 (nếu có, phân cách bởi dấu ,)",
                          ),
                          const SizedBox(height: 24),

                          // 🔹 Nút sinh tự động biến thể
                          MyButton(
                            label: "Sinh tự động biến thể",
                            onTap: () {
                              if (_selectedAttr1 == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                        "Vui lòng chọn ít nhất một thuộc tính"),
                                  ),
                                );
                                return;
                              }

                              final attr1Values = _attr1ValuesController.text
                                  .split(',')
                                  .map((e) => e.trim())
                                  .where((e) => e.isNotEmpty)
                                  .toList();

                              final attr2Values = _selectedAttr2 != null
                                  ? _attr2ValuesController.text
                                  .split(',')
                                  .map((e) => e.trim())
                                  .where((e) => e.isNotEmpty)
                                  .toList()
                                  : <String>[];

                              bloc.add(CategoryEvent.generateVariantsAuto(
                                skuPrefix: _skuController.text.trim(),
                                attr1Id: _selectedAttr1!,
                                attr1Values: attr1Values,
                                attr2Id: _selectedAttr2,
                                attr2Values: attr2Values,
                                tempInfo: widget.tempInfo,
                              ));
                            },
                          ),
                          const SizedBox(height: 30),

                          // 🔹 Hiển thị danh sách biến thể tạm thời
                          if (variantTemps.isNotEmpty)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Danh sách biến thể đã sinh:",
                                  style: AppTextStyle.montStyle.copyWith(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ...variantTemps.map((v) => Container(
                                  margin:
                                  const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: Colors.grey.shade300),
                                    borderRadius:
                                    BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    "SKU: ${v.sku}\nThuộc tính: ${v.options.map((o) => o.value).join(' - ')}",
                                  ),
                                )),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),

                  // 🔹 Nút hoàn tất
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: MyButton(
                      width: screen.width * 0.6,
                      label: "Hoàn tất tạo sản phẩm",
                      onTap: () {
                        bloc.add(CategoryEvent.saveTempInfo(
                          name: widget.tempInfo.name,
                          price: widget.tempInfo.price,
                          amount: widget.tempInfo.amount,
                          discount: widget.tempInfo.discount,
                          description: widget.tempInfo.description,
                          categoryId: widget.tempInfo.categoryId,
                          image: widget.tempInfo.imageUrl ?? "",
                        ));
                        Future.delayed(const Duration(milliseconds: 300), () {
                          bloc.add(const CategoryEvent.submitFullProduct());
                        });
                      },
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
