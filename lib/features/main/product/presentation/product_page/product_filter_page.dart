import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/constants/strings.dart';
import '../../../../../core/constants/ui_values.dart';
import '../../../../../widgets/my_app_bar.dart';

class ProductFilterPage extends StatefulWidget {
  final String? initialPriceSort;
  final String? initialRatingSort;
  final bool initialIsNewest;
  final double? initialMinPrice;
  final double? initialMaxPrice;

  const ProductFilterPage({
    super.key,
    this.initialPriceSort,
    this.initialRatingSort,
    this.initialIsNewest = false,
    this.initialMinPrice,
    this.initialMaxPrice,
  });

  @override
  State<ProductFilterPage> createState() => _ProductFilterPageState();
}

class _ProductFilterPageState extends State<ProductFilterPage> {
  late String? _selectedPriceSort;
  late String? _selectedRatingSort;
  late bool _isNewest;
  final TextEditingController _minPriceController = TextEditingController();
  final TextEditingController _maxPriceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedPriceSort = widget.initialPriceSort;
    _selectedRatingSort = widget.initialRatingSort;
    _isNewest = widget.initialIsNewest;
    
    if (widget.initialMinPrice != null) {
      _minPriceController.text = widget.initialMinPrice!.toStringAsFixed(0);
    }
    if (widget.initialMaxPrice != null) {
      _maxPriceController.text = widget.initialMaxPrice!.toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _minPriceController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: const MyAppBar(),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: AppPadding.pageHorizontalPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Text(
                    'BỘ LỌC TÌM KIẾM',
                    style: AppTextStyle.headerStyle.copyWith(
                      color: AppColor.blackColor,
                      fontSize: 20,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Giá tiền',
                    style: AppTextStyle.montStyle.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColor.blackColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildCompactSortOption(
                          svgIcon: AppString.arrowDownSvg,
                          value: 'price_asc',
                          title: 'Thấp đến cao',
                          isSelected: _selectedPriceSort == 'price_asc',
                          onTap: () {
                            setState(() {
                              _selectedPriceSort = _selectedPriceSort == 'price_asc' ? null : 'price_asc';
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildCompactSortOption(
                          svgIcon: AppString.arrowUpSvg,
                          value: 'price_desc',
                          title: 'Cao đến thấp',
                          isSelected: _selectedPriceSort == 'price_desc',
                          onTap: () {
                            setState(() {
                              _selectedPriceSort = _selectedPriceSort == 'price_desc' ? null : 'price_desc';
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 20),
                  Text(
                    'Đánh giá',
                    style: AppTextStyle.montStyle.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColor.blackColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildCompactSortOption(
                          icon: Icons.star_outline_rounded,
                          iconColor: Colors.amber,
                          value: 'rating_asc',
                          title: 'Thấp đến cao',
                          isSelected: _selectedRatingSort == 'rating_asc',
                          onTap: () {
                            setState(() {
                              _selectedRatingSort = _selectedRatingSort == 'rating_asc' ? null : 'rating_asc';
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildCompactSortOption(
                          icon: Icons.star_rounded,
                          iconColor: Colors.amber,
                          value: 'rating_desc',
                          title: 'Cao đến thấp',
                          isSelected: _selectedRatingSort == 'rating_desc',
                          onTap: () {
                            setState(() {
                              _selectedRatingSort = _selectedRatingSort == 'rating_desc' ? null : 'rating_desc';
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Hàng mới về',
                    style: AppTextStyle.montStyle.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColor.blackColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildCompactSortOption(
                          icon: Icons.fiber_new_rounded,
                          value: 'newest',
                          title: 'Mới nhất',
                          isSelected: _isNewest,
                          onTap: () {
                            setState(() {
                              _isNewest = !_isNewest;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(child: SizedBox()),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Khoảng giá',
                    style: AppTextStyle.montStyle.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColor.blackColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tối thiểu',
                              style: AppTextStyle.montStyle.copyWith(
                                fontSize: 13,
                                color: AppColor.blackColor.withOpacity(0.6),
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _minPriceController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                hintText: '0',
                                hintStyle: AppTextStyle.montStyle.copyWith(
                                  color: AppColor.greyBorderColor,
                                  fontSize: 14,
                                ),
                                suffixText: 'đ',
                                suffixStyle: AppTextStyle.montStyle.copyWith(
                                  color: AppColor.blackColor,
                                  fontSize: 14,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(
                                    color: AppColor.greyBorderColor,
                                    width: 1.5,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(
                                    color: AppColor.primaryColor,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tối đa',
                              style: AppTextStyle.montStyle.copyWith(
                                fontSize: 13,
                                color: AppColor.blackColor.withOpacity(0.6),
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _maxPriceController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                hintText: '10,000,000',
                                hintStyle: AppTextStyle.montStyle.copyWith(
                                  color: AppColor.greyBorderColor,
                                  fontSize: 14,
                                ),
                                suffixText: 'đ',
                                suffixStyle: AppTextStyle.montStyle.copyWith(
                                  color: AppColor.blackColor,
                                  fontSize: 14,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(
                                    color: AppColor.greyBorderColor,
                                    width: 1.5,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(
                                    color: AppColor.primaryColor,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColor.whiteColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedPriceSort = null;
                        _selectedRatingSort = null;
                        _isNewest = false;
                        _minPriceController.clear();
                        _maxPriceController.clear();
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColor.whiteColor,
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(
                          color: AppColor.primaryColor,
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'Đặt lại',
                          style: AppTextStyle.montStyle.copyWith(
                            color: AppColor.primaryColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      final minPrice = _minPriceController.text.isEmpty
                          ? null 
                          : double.tryParse(_minPriceController.text.replaceAll(',', ''));
                      final maxPrice = _maxPriceController.text.isEmpty 
                          ? null 
                          : double.tryParse(_maxPriceController.text.replaceAll(',', ''));
                      
                      context.pop({
                        'priceSort': _selectedPriceSort,
                        'ratingSort': _selectedRatingSort,
                        'isNewest': _isNewest,
                        'minPrice': minPrice,
                        'maxPrice': maxPrice,
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColor.primaryColor,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Center(
                        child: Text(
                          'Áp dụng',
                          style: AppTextStyle.montStyle.copyWith(
                            color: AppColor.whiteColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10)
        ],
      ),
    );
  }

  Widget _buildCompactSortOption({
    IconData? icon,
    String? svgIcon,
    Color? iconColor,
    required String value,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? AppColor.primaryColor : AppColor.whiteColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColor.primaryColor : AppColor.greyBorderColor,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (svgIcon != null) ...[
              SvgPicture.asset(
                svgIcon,
                width: 18,
                height: 18,
                colorFilter: ColorFilter.mode(
                  isSelected 
                      ? AppColor.whiteColor 
                      : (iconColor ?? AppColor.blackColor.withOpacity(0.7)),
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(width: 8),
            ] else if (icon != null) ...[
              Icon(
                icon,
                size: 18,
                color: isSelected 
                    ? AppColor.whiteColor 
                    : (iconColor ?? AppColor.blackColor.withOpacity(0.7)),
              ),
              const SizedBox(width: 8),
            ],
            Text(
              title,
              style: AppTextStyle.montStyle.copyWith(
                fontSize: 14,
                color: isSelected ? AppColor.whiteColor : AppColor.blackColor,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
