import 'package:flutter/material.dart';
import '../core/constants/ui_values.dart';
import 'package:intl/intl.dart';

class ProductCardHorizontal extends StatelessWidget {
  final String name;
  final String imageUrl;
  final int price;
  final double rating;
  final int sold;
  final int discount;
  final VoidCallback? onTap;

  const ProductCardHorizontal({
    super.key,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.rating,
    required this.sold,
    this.discount = 0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final formatPrice = NumberFormat('#,###', 'vi_VN');
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        splashColor: AppColor.primaryColor.withOpacity(0.15),
        highlightColor: AppColor.primaryColor.withOpacity(0.05),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: AppColor.whiteColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColor.greyBorderColor.withOpacity(0.08),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
                child: SizedBox(
                  width: 120,
                  height: 120,
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.image_not_supported),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle.montStyle.copyWith(
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                          color: AppColor.blackColor,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "${formatPrice.format(price * (1 - discount / 100))}₫",
                        style: AppTextStyle.montStyle.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: AppColor.primaryColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          if (discount > 0)
                            Text(
                              "${formatPrice.format(price)} ",
                              style: AppTextStyle.montStyle.copyWith(
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.lineThrough,
                                decorationColor:
                                AppColor.greyIconColor.withOpacity(0.8),
                                fontSize: 14,
                                color: AppColor.greyIconColor.withOpacity(0.8),
                              ),
                            ),
                          const SizedBox(width: 6),
                          if (discount > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColor.secondaryColor,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '-$discount%',
                                style: AppTextStyle.montStyle.copyWith(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColor.blackColor,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.star, size: 14, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text(
                            '$rating',
                            style: AppTextStyle.montStyle.copyWith(
                              fontSize: 12,
                              color: Colors.grey[800],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Đã bán $sold',
                            style: AppTextStyle.montStyle.copyWith(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
