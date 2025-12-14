import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/models/product/product_model.dart';
import 'package:tekka_flutter_project/widgets/product_card.dart';

enum SortType { none, price, sold, rating }

enum SortDirection { none, asc, desc }

class PriceRange {
  final double? min;
  final double? max;

  PriceRange({this.min, this.max});

  bool get hasRange => min != null || max != null;
}

class ProductGridWithFilters extends StatefulWidget {
  final List<Product> products;
  final bool hasMore;
  final bool isLoadingMore;
  final ScrollController scrollController;

  const ProductGridWithFilters({
    super.key,
    required this.products,
    required this.hasMore,
    required this.isLoadingMore,
    required this.scrollController,
  });

  @override
  State<ProductGridWithFilters> createState() => _ProductGridWithFiltersState();
}

class _ProductGridWithFiltersState extends State<ProductGridWithFilters> {
  SortType _sortType = SortType.sold;
  SortDirection _sortDirection = SortDirection.desc;
  PriceRange _priceRange = PriceRange();

  List<Product> get _sortedProducts {
    var products = List<Product>.from(widget.products);

    if (_priceRange.hasRange) {
      products = products.where((product) {
        final price = _getDisplayPrice(product);
        if (_priceRange.min != null && price < _priceRange.min!) return false;
        if (_priceRange.max != null && price > _priceRange.max!) return false;
        return true;
      }).toList();
    }

    // Sort
    if (_sortType == SortType.price) {
      products.sort((a, b) {
        final compare = _getDisplayPrice(a).compareTo(_getDisplayPrice(b));
        return _sortDirection == SortDirection.asc ? compare : -compare;
      });
    } else if (_sortType == SortType.sold) {
      products.sort((a, b) => (b.totalSold ?? 0).compareTo(a.totalSold ?? 0));
    } else if (_sortType == SortType.rating) {
      products.sort((a, b) => (b.totalScore ?? 0).compareTo(a.totalScore ?? 0));
    }

    return products;
  }

  void _onSortTap(SortType type) {
    setState(() {
      if (_sortType == type) {
        if (type == SortType.price) {
          _sortDirection = _sortDirection == SortDirection.asc
              ? SortDirection.desc
              : SortDirection.asc;
        } else {
          _sortType = SortType.none;
          _sortDirection = SortDirection.none;
        }
      } else {
        _sortType = type;
        _sortDirection =
            type == SortType.price ? SortDirection.asc : SortDirection.desc;
      }
    });
  }

  void _showPriceRangeDialog() async {
    final minController = TextEditingController(
      text: _priceRange.min?.toStringAsFixed(0) ?? '',
    );
    final maxController = TextEditingController(
      text: _priceRange.max?.toStringAsFixed(0) ?? '',
    );

    final result = await showDialog<PriceRange>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return Dialog(
          backgroundColor: AppColor.whiteColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(
              color: AppColor.primaryColor,
              width: 0.8,
            ),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 40),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'KHOẢNG GIÁ',
                  style: AppTextStyle.montStyle.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColor.primaryColor,
                  ),
                ),
                const SizedBox(height: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tối thiểu',
                      style: AppTextStyle.montStyle.copyWith(
                        fontSize: 14,
                        color: AppColor.blackColor.withOpacity(0.8),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: minController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        suffixText: 'đ',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: AppColor.primaryColor,
                            width: 2,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Tối đa',
                      style: AppTextStyle.montStyle.copyWith(
                        fontSize: 14,
                        color: AppColor.blackColor.withOpacity(0.8),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: maxController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        suffixText: 'đ',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: AppColor.primaryColor,
                            width: 2,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(ctx, PriceRange());
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: AppColor.primaryColor,
                            width: 0.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          backgroundColor: Colors.white,
                        ),
                        child: Text(
                          'Hủy',
                          style: AppTextStyle.montStyle.copyWith(
                            color: AppColor.primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          final min = double.tryParse(minController.text);
                          final max = double.tryParse(maxController.text);
                          Navigator.pop(ctx, PriceRange(min: min, max: max));
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColor.primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text(
                          'Áp dụng',
                          style: AppTextStyle.montStyle.copyWith(
                            color: AppColor.whiteColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (result != null) {
      setState(() {
        _priceRange = result;
      });
    }
  }

  int _getDisplayPrice(Product product) {
    int displayPrice = product.price;
    if (product.variants != null && product.variants!.isNotEmpty) {
      final variantPrices = product.variants!
          .where((v) => v.price != null)
          .map((v) => v.price!)
          .toList();
      if (variantPrices.isNotEmpty) {
        displayPrice = variantPrices.reduce((a, b) => a < b ? a : b);
      }
    }
    return displayPrice;
  }

  Widget _buildSortButton({
    required String label,
    required SortType type,
    required bool isSelected,
    bool showArrow = false,
  }) {
    IconData? icon;
    if (showArrow && isSelected) {
      icon = _sortDirection == SortDirection.asc
          ? Icons.arrow_upward
          : Icons.arrow_downward;
    } else if (showArrow) {
      icon = Icons.unfold_more;
    }

    return InkWell(
      onTap: () => _onSortTap(type),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: AppTextStyle.contentStyle.copyWith(
                fontSize: 12,
                color: isSelected ? AppColor.primaryColor : AppColor.blackColor,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            if (icon != null) ...[
              const SizedBox(width: 4),
              Icon(
                icon,
                size: 16,
                color: isSelected
                    ? AppColor.primaryColor
                    : AppColor.greyContentColor,
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: AppColor.greyContentColor.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Không tìm thấy sản phẩm',
              style: AppTextStyle.contentStyle.copyWith(
                color: AppColor.greyContentColor,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    final sortedProducts = _sortedProducts;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: const BoxDecoration(
            color: AppColor.whiteColor,
            border: Border(
              bottom: BorderSide(color: AppColor.greyBorderColor, width: 0.5),
            ),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildSortButton(
                  label: 'Giá',
                  type: SortType.price,
                  isSelected: _sortType == SortType.price,
                  showArrow: true,
                ),
                _buildSortButton(
                  label: 'Bán chạy',
                  type: SortType.sold,
                  isSelected: _sortType == SortType.sold,
                ),
                _buildSortButton(
                  label: 'Đánh giá tốt',
                  type: SortType.rating,
                  isSelected: _sortType == SortType.rating,
                ),
                InkWell(
                  onTap: _showPriceRangeDialog,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _priceRange.hasRange
                              ? Icons.filter_alt
                              : Icons.filter_alt_outlined,
                          size: 18,
                          color: _priceRange.hasRange
                              ? AppColor.primaryColor
                              : AppColor.blackColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Khoảng giá',
                          style: AppTextStyle.contentStyle.copyWith(
                            fontSize: 12,
                            fontWeight: _priceRange.hasRange
                                ? FontWeight.w600
                                : FontWeight.normal,
                            color: _priceRange.hasRange
                                ? AppColor.primaryColor
                                : AppColor.blackColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Column(
            children: [
              Expanded(
                child: GridView.builder(
                  controller: widget.scrollController,
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.56,
                  ),
                  itemCount: sortedProducts.length,
                  itemBuilder: (context, index) {
                    final product = sortedProducts[index];
                    final displayPrice = _getDisplayPrice(product);
                    final rating = product.totalScore.clamp(0, 5).toDouble();

                    return ProductCard(
                      name: product.name,
                      imageUrl: product.imageUrl ?? '',
                      price: displayPrice,
                      rating: rating,
                      sold: product.totalSold ?? 0,
                      discount: product.discount ?? 0,
                      onTap: () {
                        context.pushNamed(
                          "product-detail-page",
                          pathParameters: {"id": product.id.toString()},
                        );
                      },
                    );
                  },
                ),
              ),
              if (widget.isLoadingMore)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Text(
                      'Đang tải...',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),
              // if (!widget.hasMore && sortedProducts.isNotEmpty)
              //   const Padding(
              //     padding: EdgeInsets.symmetric(vertical: 16),
              //     child: Center(
              //       child: Text(
              //         'Hết sản phẩm rồi',
              //         style: TextStyle(
              //           fontSize: 14,
              //           color: Colors.grey,
              //         ),
              //       ),
              //     ),
              //   ),
            ],
          ),
        ),
      ],
    );
  }
}
