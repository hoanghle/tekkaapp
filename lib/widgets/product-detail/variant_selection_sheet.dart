import 'package:flutter/material.dart';
import '../../core/constants/ui_values.dart';
import '../../models/variants/variant_model.dart';
import '../../models/cart/cart_item_model.dart';

class VariantSelectionSheet extends StatefulWidget {
  final List<Variant> variants;
  final Function(Variant, int) onVariantSelected;
  final List<CartItem> cartItems;
  final int productId;
  final int productDiscount;

  const VariantSelectionSheet({
    super.key,
    required this.variants,
    required this.onVariantSelected,
    required this.cartItems,
    required this.productId,
    required this.productDiscount,
  });

  @override
  State<VariantSelectionSheet> createState() => _VariantSelectionSheetState();
}

class _VariantSelectionSheetState extends State<VariantSelectionSheet> {
  Variant? _selectedVariant;
  int _quantity = 1;

  int _getQuantityInCart(int variantId) {
    final cartItem = widget.cartItems.firstWhere(
      (item) => item.productId == widget.productId && item.variantId == variantId,
      orElse: () => const CartItem(),
    );
    return cartItem.quantity;
  }

  int _getAvailableAmount(Variant variant) {
    final inCart = _getQuantityInCart(variant.id);
    final stock = variant.amount ?? 0;
    return stock - inCart;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Chọn phân loại',
                style: AppTextStyle.montStyle.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: widget.variants.length,
              itemBuilder: (context, index) {
                final variant = widget.variants[index];
                final isSelected = _selectedVariant?.id == variant.id;
                
                final options = variant.options ?? [];
                final label = options.map((opt) => opt.value ?? '').join(' - ');

                return InkWell(
                  onTap: () {
                    setState(() {
                      _selectedVariant = variant;
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: isSelected ? AppColor.primaryColor : Colors.grey.shade300,
                        width: isSelected ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      color: isSelected ? AppColor.primaryColor.withOpacity(0.05) : Colors.white,
                    ),
                    child: Row(
                      children: [
                        if (variant.imageUrl != null && variant.imageUrl!.isNotEmpty)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              variant.imageUrl!,
                              width: 65,
                              height: 65,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                width: 65,
                                height: 65,
                                color: Colors.grey.shade200,
                                child: const Icon(Icons.image_not_supported),
                              ),
                            ),
                          ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                label.isNotEmpty ? label : 'Phân loại ${index + 1}',
                                style: AppTextStyle.montStyle.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Builder(
                                builder: (context) {
                                  final variantPrice = variant.price ?? 0;
                                  final discount = widget.productDiscount;
                                  final priceAfterDiscount = (variantPrice * (1 - discount / 100)).round();
                                  
                                  return Row(
                                    children: [
                                      if (discount > 0) ...[
                                        Text(
                                          '${variantPrice.toString()} đ',
                                          style: AppTextStyle.montStyle.copyWith(
                                            color: Colors.grey,
                                            fontSize: 12,
                                            decoration: TextDecoration.lineThrough,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                      ],
                                      Text(
                                        '${priceAfterDiscount.toString()} đ',
                                        style: AppTextStyle.montStyle.copyWith(
                                          color: AppColor.primaryColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                              if (variant.amount != null) ...[
                                Text(
                                  'Còn ${variant.amount} sản phẩm',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                if (_getQuantityInCart(variant.id) > 0)
                                  Text(
                                    'Trong giỏ: ${_getQuantityInCart(variant.id)}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.orange.shade700,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                              ],
                            ],
                          ),
                        ),
                        if (isSelected)
                          const Icon(
                            Icons.check_circle,
                            color: AppColor.primaryColor,
                            size: 24,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Row(
            children: [
              Text(
                'Số lượng:',
                style: AppTextStyle.montStyle.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: _quantity > 1
                    ? () => setState(() => _quantity--)
                    : null,
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _quantity.toString(),
                  style: AppTextStyle.montStyle.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () {
                  if (_selectedVariant == null) return;
                  final availableAmount = _getAvailableAmount(_selectedVariant!);
                  if (_quantity < availableAmount) {
                    setState(() => _quantity++);
                  }
                },
              ),
            ],
          ),

          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _selectedVariant != null && _getAvailableAmount(_selectedVariant!) > 0
                  ? () {
                      Navigator.pop(context);
                      widget.onVariantSelected(_selectedVariant!, _quantity);
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primaryColor,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                disabledBackgroundColor: Colors.grey.shade300,
              ),
              child: Text(
                'Thêm vào giỏ hàng',
                style: AppTextStyle.montStyle.copyWith(
                  color: _selectedVariant != null && _getAvailableAmount(_selectedVariant!) > 0
                      ? Colors.white
                      : Colors.grey.shade600,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
