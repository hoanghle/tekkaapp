import 'package:flutter/material.dart';
import '../../../../core/constants/ui_values.dart';
import '../../../../widgets/my_back_header.dart';
import '../../../../widgets/my_button.dart';
import '../../../../widgets/my_dropdown_button.dart';
import '../../../../widgets/my_text_field.dart';

class CreateProductVariantPage extends StatefulWidget {
  final List<Map<String, dynamic>> attributes;

  const CreateProductVariantPage({
    super.key,
    required this.attributes,
  });

  @override
  State<CreateProductVariantPage> createState() =>
      _CreateProductVariantPageState();
}

class _CreateProductVariantPageState extends State<CreateProductVariantPage> {
  final TextEditingController _skuPrefixController = TextEditingController();
  int? _selectedAttr1;
  int? _selectedAttr2;

  @override
  void dispose() {
    _skuPrefixController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size screen = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      body: SafeArea(
        child: Padding(
          padding: AppPadding.pageHorizontalPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const MyBackHeader(),
              const SizedBox(height: 10),
              Text(
                "TẠO BIẾN THỂ SẢN PHẨM",
                style: AppTextStyle.montStyle.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              // SKU prefix
              MyTextField(
                controller: _skuPrefixController,
                label: "SKU gốc (prefix)",
                hintText: "vd: iphone15-",
              ),
              const SizedBox(height: 20),

              // Dropdown chọn attr 1
              MyDropdownButton<int>(
                label: "Thuộc tính chính 1",
                value: _selectedAttr1,
                items: widget.attributes
                    .map((attr) => DropdownMenuItem<int>(
                  value: attr['id'] as int,
                  child: Text(attr['name']),
                ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedAttr1 = value;
                    if (_selectedAttr2 == _selectedAttr1) _selectedAttr2 = null;
                  });
                },
              ),
              const SizedBox(height: 20),

              // Dropdown chọn attr 2 (optional)
              MyDropdownButton<int>(
                label: "Thuộc tính chính 2 (tuỳ chọn)",
                value: _selectedAttr2,
                items: widget.attributes
                    .where((attr) => attr['id'] != _selectedAttr1)
                    .map((attr) => DropdownMenuItem<int>(
                  value: attr['id'] as int,
                  child: Text(attr['name']),
                ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedAttr2 = value;
                  });
                },
              ),
              const SizedBox(height: 30),

              // Nút sinh biến thể
              Center(
                child: MyButton(
                  width: screen.width * 0.6,
                  label: "Sinh biến thể",
                  onTap: () {
                    if (_selectedAttr1 == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Vui lòng chọn ít nhất 1 thuộc tính"),
                        ),
                      );
                      return;
                    }

                    final attr1 = widget.attributes
                        .firstWhere((e) => e['id'] == _selectedAttr1)['name'];
                    final attr2 = _selectedAttr2 != null
                        ? widget.attributes
                        .firstWhere((e) => e['id'] == _selectedAttr2)['name']
                        : null;

                    debugPrint(
                        "✅ Sinh biến thể từ SKU: ${_skuPrefixController.text}");
                    debugPrint(
                        "➡️ Thuộc tính chính 1: $attr1 | Thuộc tính chính 2: $attr2");
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
