import 'package:flutter/material.dart';
import 'package:markdown_widget/markdown_widget.dart';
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
      body: Padding(
        padding: AppPadding.pageHorizontalPadding,
        child: ListView(
          children: [
            _buildComparedProductsHeader(),
            const SizedBox(height: 12),
            _buildProductNamesRow(),
            const SizedBox(height: 30),
            Text(
              "Giá sau giảm",
              style: AppTextStyle.lableStyle.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            _buildProductPricesRow(),
            const SizedBox(height: 16),

            /// Attribute comparison block
            ...allAttributes.map((attr) => _buildAttributeRow(attr, products)),
            const SizedBox(height: 30),

            const Divider(height: 1),
            const SizedBox(height: 16),

            _buildAiCommentHeader(),
            const SizedBox(height: 4),
            _buildMarkdown(aiMessage),
          ],
        ),
      ),
    );
  }

  Widget _buildComparedProductsHeader() {
    return Text(
      'Danh sách sản phẩm được so sánh:',
      style: AppTextStyle.lableStyle.copyWith(fontSize: 16),
    );
  }

  Widget _buildProductNamesRow() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: products
            .map(
              (p) => Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.blue.shade50,
                  ),
                  child: Center(
                    child: Text(
                      p.productName,
                      textAlign: TextAlign.center,
                      style: AppTextStyle.lableStyle,
                    ),
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildProductPricesRow() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: products
            .map(
              (p) => Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Text(
                    p.productFinalPrice,
                    textAlign: TextAlign.left,
                    style: AppTextStyle.contentStyle,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildAiCommentHeader() {
    return Row(
      children: [
        Image.asset(AppString.mascotFull, width: 36, height: 36),
        const SizedBox(width: 4),
        Text(
          "Nhận xét của AI Tebo",
          style: AppTextStyle.lableStyle.copyWith(fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildMarkdown(String markdown) {
    final cleanedMarkdown = _removeCodeBlocks(markdown);
    return MarkdownBlock(
      data: cleanedMarkdown,
      config: MarkdownConfig(
        configs: const [
          PConfig(
            textStyle: TextStyle(
              fontSize: 14,
              fontFamily: AppTextStyle.montFont,
            ),
          ),
          H1Config(
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              fontFamily: AppTextStyle.montFont,
            ),
          ),
          H2Config(
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              fontFamily: AppTextStyle.montFont,
            ),
          ),
        ],
      ),
    );
  }

  /// Loại bỏ code block (```) và giữ lại nội dung bên trong
  String _removeCodeBlocks(String markdown) {
    final codeBlockPattern =
        RegExp(r'```[a-z]*\n?([\s\S]*?)```', multiLine: true);
    return markdown.replaceAllMapped(codeBlockPattern, (match) {
      final content = match.group(1) ?? '';
      return content.trim();
    });
  }

  // attribute row
  Widget _buildAttributeRow(
    String attributeName,
    List<ProductCompareResponse> products,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: products.map((product) {
              final value = _getAttributeValue(product, attributeName);

              return Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Text(
                    value,
                    textAlign: TextAlign.left,
                    style: AppTextStyle.contentStyle.copyWith(fontSize: 14),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  /// Collect all unique attribute names from all products
  List<String> _collectAllAttributes(List<ProductCompareResponse> products) {
    final set = <String>{};

    for (var product in products) {
      for (var att in product.attributes) {
        set.add(att.attributeName);
      }
    }

    return set.toList();
  }

  /// Safe getter for attribute value
  String _getAttributeValue(ProductCompareResponse p, String attrName) {
    final att = p.attributes.firstWhere(
      (e) => e.attributeName == attrName,
      orElse: () => const ProductAttributeCompare(
        attributeName: '',
        attributeValue: '-',
      ),
    );

    return att.attributeValue.isEmpty ? '-' : att.attributeValue;
  }
}
