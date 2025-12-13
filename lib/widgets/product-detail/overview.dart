import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

class Overview extends StatefulWidget {
  final String mainImage;
  final List<String> thumbnails;
  final List<String>? thumbnailLabels;
  final List<int>? thumbnailPrices;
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
    this.thumbnailLabels,
    this.thumbnailPrices,
    required this.name,
    required this.price,
    required this.discount,
    required this.rating,
    required this.reviewsCount,
    required this.soldText,
  });

  @override
  State<Overview> createState() => _OverviewState();
}

class _OverviewState extends State<Overview> {
  late String _currentImage;
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();

    print("discount: ${widget.discount}");

    if (widget.thumbnailPrices != null && widget.thumbnailPrices!.length > 1) {
      int minIndex = 1;
      int minPrice = widget.thumbnailPrices![1];
      for (int i = 2; i < widget.thumbnailPrices!.length; i++) {
        if (widget.thumbnailPrices![i] < minPrice) {
          minPrice = widget.thumbnailPrices![i];
          minIndex = i;
        }
      }
      _currentIndex = minIndex;
      _currentImage = widget.thumbnails[minIndex];
      _pageController = PageController(initialPage: minIndex);
    } else {
      _currentIndex = 0;
      _currentImage = widget.mainImage;
      _pageController = PageController();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int currentPrice = widget.thumbnailPrices != null &&
            _currentIndex < widget.thumbnailPrices!.length
        ? widget.thumbnailPrices![_currentIndex]
        : widget.price;

    final int finalPrice =
        (currentPrice * (100 - widget.discount) / 100).round();
    final formatPrice = NumberFormat('#,###', 'vi_VN');

    return Container(
      color: AppColor.whiteColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: Stack(
              children: [
                PageView.builder(
                  controller: _pageController,
                  itemCount: widget.thumbnails.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentIndex = index;
                      _currentImage = widget.thumbnails[index];
                    });
                  },
                  itemBuilder: (context, index) {
                    return Image.network(
                      widget.thumbnails[index],
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: Colors.grey[300],
                        alignment: Alignment.center,
                        child:
                            const Icon(Icons.broken_image_outlined, size: 48),
                      ),
                    );
                  },
                ),
                if (widget.thumbnails.length > 1)
                  Positioned(
                    bottom: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_currentIndex + 1}/${widget.thumbnails.length}',
                        style: AppTextStyle.lableStyle.copyWith(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.thumbnails.isNotEmpty) ...[
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: widget.thumbnails.asMap().entries.map((entry) {
                        final index = entry.key;
                        final url = entry.value;
                        final isActive = index == _currentIndex;
                        final label = widget.thumbnailLabels != null &&
                                index < widget.thumbnailLabels!.length
                            ? widget.thumbnailLabels![index]
                            : null;

                        return GestureDetector(
                          onTap: () {
                            _pageController.animateToPage(
                              index,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          },
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            child: Column(
                              children: [
                                Container(
                                  width: 55,
                                  height: 55,
                                  decoration: BoxDecoration(
                                    borderRadius:
                                        AppBoxDecoration.buttonBorderRadius,
                                    border: Border.all(
                                      color: isActive
                                          ? AppColor.secondaryColor
                                          : AppColor.greyBorderColor
                                              .withOpacity(0.3),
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
                                ),
                                if (label != null) ...[
                                  const SizedBox(height: 4),
                                  SizedBox(
                                    width: 55,
                                    child: Text(
                                      label,
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyle.lableStyle.copyWith(
                                        fontSize: 12,
                                        color: isActive
                                            ? AppColor.secondaryColor
                                            : Colors.grey[700],
                                        fontWeight: isActive
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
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
                    if (widget.discount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColor.primaryColor.withOpacity(0.08),
                          borderRadius: AppBoxDecoration.buttonBorderRadius,
                        ),
                        child: Text(
                          "-${widget.discount}%",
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
                if (widget.discount > 0)
                  Column(
                    children: [
                      RichText(
                        text: TextSpan(
                          style: AppTextStyle.montStyle.copyWith(
                            fontSize: 18,
                            color: AppColor.blackColor,
                          ),
                          children: [
                            const TextSpan(text: 'Giá gốc: '),
                            TextSpan(
                              text: "${formatPrice.format(currentPrice)}đ",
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
                    ],
                  ),
                Container(
                  height: 1,
                  color: AppColor.greyBorderColor.withOpacity(0.5),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.name,
                  style: AppTextStyle.montStyle.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                    color: AppColor.blackColor,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  height: 1,
                  color: AppColor.greyBorderColor.withOpacity(0.5),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.orange, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      '${widget.rating} (${widget.reviewsCount}) | Đã bán ${widget.soldText}',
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
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.verified_user_outlined,
                        color: Color(0xFF0CE0AB), size: 18),
                    const SizedBox(width: 6),
                    Text(
                      'Bảo hành chính hãng 2 năm',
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
