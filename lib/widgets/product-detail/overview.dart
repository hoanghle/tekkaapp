import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

class Overview extends StatelessWidget {
  final String mainImage;
  final List<String> thumbnails;
  final String name;
  final int price;
  final int discount;
  final double rating;
  final int reviewsCount;
  final String soldText;

  const Overview({
    super.key,
    required this.mainImage,
    required this.thumbnails,
    required this.name,
    required this.price,
    required this.discount,
    required this.rating,
    required this.reviewsCount,
    required this.soldText,
  });

  @override
  Widget build(BuildContext context) {
    final int finalPrice = (price * (100 - discount) / 100).round();
    final formatPrice = NumberFormat('#,###', 'vi_VN');

    return Container(
      color: AppColor.whiteColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1, // 1:1 => hình vuông
            child: Image.network(
              mainImage,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: Colors.grey[300],
                alignment: Alignment.center,
                child: const Icon(Icons.broken_image_outlined, size: 48),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (thumbnails.isNotEmpty) ...[
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: thumbnails.map((url) {
                        final isActive = url == mainImage;
                        return Container(
                          margin: const EdgeInsets.only(right: 8),
                          width: 55,
                          height: 55,
                          decoration: BoxDecoration(
                            borderRadius:
                            AppBoxDecoration.buttonBorderRadius,
                            border: Border.all(
                              color: isActive
                                  ? AppColor.secondaryColor
                                  : AppColor.greyBorderColor.withOpacity(0.3),
                              width: 2,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius:
                            AppBoxDecoration.buttonBorderRadius,
                            child: Image.network(
                              url,
                              fit: BoxFit.cover,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      "${formatPrice.format(finalPrice)}đ",
                      style: AppTextStyle.montStyle.copyWith(
                        color: AppColor.blackColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 30,
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (discount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColor.primaryColor.withOpacity(0.08),
                          borderRadius: AppBoxDecoration.buttonBorderRadius,
                        ),
                        child: Text(
                          "-$discount%",
                          style: AppTextStyle.montStyle.copyWith(
                            color: AppColor.primaryColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                RichText(
                  text: TextSpan(
                    style: AppTextStyle.montStyle.copyWith(
                      fontSize: 18,
                      color: AppColor.blackColor,
                    ),
                    children: [
                      const TextSpan(text: 'Giá gốc: '),
                      TextSpan(
                        text: "${formatPrice.format(price)}đ",
                        style: AppTextStyle.montStyle.copyWith(
                          fontSize: 18,
                          color: AppColor.blackColor,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  height: 1,
                  color: AppColor.greyBorderColor.withOpacity(0.5),
                ),
                const SizedBox(height: 10),
                Text(
                  name,
                  style: AppTextStyle.montStyle.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                    color: AppColor.blackColor,
                  ),
                ),
                Container(
                  height: 1,
                  color: AppColor.greyBorderColor.withOpacity(0.5),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.orange, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      '$rating ($reviewsCount) | Đã bán $soldText',
                      style: AppTextStyle.montStyle.copyWith(
                        color: AppColor.blackColor.withOpacity(0.8),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  height: 1,
                  color: AppColor.greyBorderColor.withOpacity(0.5),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.local_shipping_outlined,
                        color: Color(0xFF0CE0AB), size: 18),
                    const SizedBox(width: 6),
                    Text(
                      'Miễn phí giao hàng trong 48h',
                      style: AppTextStyle.montStyle.copyWith(
                        color: AppColor.blackColor.withOpacity(0.8),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(Icons.verified_user_outlined,
                        color: Color(0xFF0CE0AB), size: 18),
                    const SizedBox(width: 6),
                    Text(
                      'Bảo hành 2 năm',
                      style: AppTextStyle.montStyle.copyWith(
                        color: AppColor.blackColor.withOpacity(0.8),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
