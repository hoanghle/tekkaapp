import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/widgets/product_card.dart';

class Recommend extends StatelessWidget {
  final String title;
  final List<Map<String, dynamic>> products;

  const Recommend({
    super.key,
    this.title = "Có thể bạn sẽ thích",
    required this.products,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColor.whiteColor,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              title,
              style: AppTextStyle.lableStyle.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColor.blackColor,
              ),
            ),
          ),
          SizedBox(
            height: 320,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: products.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final item = products[index];
                return SizedBox(
                  width: 170,
                  child: ProductCard(
                    name: item["name"],
                    imageUrl: item["imageUrl"],
                    price: item["price"],
                    rating: item["rating"],
                    sold: item["sold"],
                    discount: item["discount"] ?? 0,
                    onTap: item["onTap"],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 25),
        ],
      ),
    );
  }
}
