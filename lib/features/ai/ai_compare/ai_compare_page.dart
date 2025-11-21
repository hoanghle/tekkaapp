import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';

class CompareScreen extends StatelessWidget {
  const CompareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Hardcoded sample products
    final products = [
      {
        'name': 'Điện thoại A',
        'storage': '128GB',
        'display': '6.1 inch OLED',
        'audio': 'Stereo'
      },
      {
        'name': 'Điện thoại B',
        'storage': '256GB',
        'display': '6.5 inch AMOLED',
        'audio': 'Dolby Atmos'
      },
      {
        'name': 'Điện thoại C',
        'storage': '512GB',
        'display':
            '6.5 inch AMOLED',
        'audio': 'Stereo'
      },
    ];

    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: MyAppBar(
        title: 'So sánh sản phẩm'.toUpperCase(),
        isLeadingImplied: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Danh sách sản phẩm được so sánh:',
                style: AppTextStyle.lableStyle.copyWith(fontSize: 16),
              ),
              const SizedBox(height: 12),

              /// Product names row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                          child: Column(
                            children: [
                              Text(
                                p['name']!,
                                textAlign: TextAlign.center,
                                style: AppTextStyle.lableStyle,
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),

              const SizedBox(height: 30),

              /// Specs table
              _buildSpecRow('Dung lượng lưu trữ', products, 'storage'),
              _buildSpecRow('Màn hình', products, 'display'),
              _buildSpecRow('Âm thanh', products, 'audio'),

              // AI compare
              Row(
                children: [
                  Image.asset(AppString.aiSparkleIcon, width: 24, height: 24),
                  const SizedBox(width: 8),
                  Text("Nhận xét của AI",
                      style: AppTextStyle.contentStyle
                          .copyWith(fontWeight: FontWeight.w600)),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                "Về so sánh, thực chất cả 3 thiết bị đều tương đồng về mặt giá cả...",
                style: AppTextStyle.contentStyle.copyWith(
                  fontWeight: FontWeight.normal,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpecRow(
      String label, List<Map<String, String>> products, String field) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyle.lableStyle.copyWith(fontSize: 16),
        ),
        const SizedBox(height: 8),
        Row(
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
                      p[field]!,
                      textAlign: TextAlign.center,
                      style: AppTextStyle.contentStyle,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 22),
      ],
    );
  }
}
