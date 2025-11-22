import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/models/ai_agent/product_compare_response.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';

class AiCompareResultScreen extends StatelessWidget {
  final List<ProductCompareResponse> products;
  final String aiMessage;

  const AiCompareResultScreen({
    super.key,
    required this.products,
    required this.aiMessage,
  });

  @override
  Widget build(BuildContext context) {
    final allAttributes = _collectAllAttributes(products);

    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: const MyAppBar(
        title: 'SO SÁNH SẢN PHẨM',
        isLeadingImplied: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Product names row
            Text(
              'Danh sách sản phẩm được so sánh:',
              style: AppTextStyle.lableStyle.copyWith(fontSize: 16),
            ),
            const SizedBox(height: 12),
            Row(
              children: products
                  .map(
                    (product) => Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.blue.shade50,
                        ),
                        child: Text(
                          product.productName,
                          textAlign: TextAlign.center,
                          style: AppTextStyle.lableStyle,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 30),

            /// Attributes comparison table
            ...allAttributes.map(
              (attrName) => _buildAttributeRow(
                attrName,
                products,
              ),
            ),
            const SizedBox(height: 30),
            const Divider(height: 1),
            const SizedBox(height: 16),
            Row(
              children: [
                Image.asset(AppString.mascotFull, width: 36, height: 36),
                const SizedBox(width: 4),
                Text(
                  "Nhận xét của AI Tebo",
                  style: AppTextStyle.lableStyle.copyWith(fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              aiMessage,
              style: AppTextStyle.contentStyle.copyWith(fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }

  /// Lấy toàn bộ attribute_name từ tất cả sản phẩm (unique + giữ thứ tự)
  List<String> _collectAllAttributes(List<ProductCompareResponse> products) {
    final Set<String> names = {};

    for (var p in products) {
      for (var att in p.attributes) {
        names.add(att.attributeName);
      }
    }
    return names.toList();
  }

  /// Tạo dòng so sánh cho một thuộc tính
  Widget _buildAttributeRow(
    String attributeName,
    List<ProductCompareResponse> products,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Attribute Name
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(
            attributeName,
            style: AppTextStyle.lableStyle.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        /// Values Row
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: products.map((product) {
            final value = product.attributes
                .firstWhere(
                  (att) => att.attributeName == attributeName,
                  orElse: () => const ProductAttributeCompare(
                    attributeName: "",
                    attributeValue: "-",
                  ),
                )
                .attributeValue;

            return Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 6),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Text(
                  value.isEmpty ? "-" : value,
                  textAlign: TextAlign.left,
                  style: AppTextStyle.contentStyle.copyWith(fontSize: 14),
                ),
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 18),
      ],
    );
  }
}
