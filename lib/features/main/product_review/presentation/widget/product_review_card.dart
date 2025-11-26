import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/models/product/product_model.dart';

class ProductReviewCard extends StatefulWidget {
  final Product product;
  final dynamic orderItem;
  final int rating;
  final TextEditingController controller;
  final bool isReviewed;
  final bool isLoading;
  final bool isSubmitting;
  final List<File> images;
  final Function(int) onRatingChanged;
  final Function(List<File>) onImagesChanged;
  final VoidCallback onSubmit;

  const ProductReviewCard({
    super.key,
    required this.product,
    required this.orderItem,
    required this.rating,
    required this.controller,
    required this.isReviewed,
    required this.isLoading,
    required this.isSubmitting,
    required this.images,
    required this.onRatingChanged,
    required this.onImagesChanged,
    required this.onSubmit,
  });

  @override
  State<ProductReviewCard> createState() => _ProductReviewCardState();
}

class _ProductReviewCardState extends State<ProductReviewCard> {
  final ImagePicker _picker = ImagePicker();
  static const int _maxImages = 3;

  Future<void> _pickImage() async {
    if (widget.images.length >= _maxImages) {
      _showSnackBar('Chỉ được chọn tối đa $_maxImages ảnh', Colors.orange);
      return;
    }

    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (image != null) {
        final updatedImages = [...widget.images, File(image.path)];
        widget.onImagesChanged(updatedImages);
      }
    } catch (e) {
      _showSnackBar('Không thể chọn ảnh', Colors.red);
    }
  }

  void _removeImage(int index) {
    final updatedImages = List<File>.from(widget.images);
    updatedImages.removeAt(index);
    widget.onImagesChanged(updatedImages);
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  widget.product.imageUrl ?? '',
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 60,
                    height: 60,
                    color: Colors.grey[200],
                    child: const Icon(Icons.image, color: Colors.grey),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.product.name,
                      style: AppTextStyle.contentStyle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    if (widget.orderItem.variant?.options != null)
                      Text(
                        'Phân loại: ${widget.orderItem.variant.options.map((o) => o.value).join('- ')}',
                        style: AppTextStyle.montStyle,
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (widget.isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(),
              ),
            ),

          if (widget.isReviewed)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.withOpacity(0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Đã đánh giá sản phẩm này',
                    style: TextStyle(color: Colors.green, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          if (!widget.isLoading && !widget.isReviewed) ...[
            Row(
              children: [
                const Text('Chất lượng: '),
                ...List.generate(5, (index) {
                  final rating = index + 1;
                  return GestureDetector(
                    onTap: () => widget.onRatingChanged(rating),
                    child: Icon(
                      Icons.star,
                      size: 28,
                      color: rating <= widget.rating ? AppColor.starColor : Colors.grey[300],
                    ),
                  );
                }),
              ],
            ),
            const SizedBox(height: 12),

            TextField(
              controller: widget.controller,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Chia sẻ trải nghiệm của bạn về sản phẩm này...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColor.primaryColor),
                ),
                contentPadding: const EdgeInsets.all(12),
              ),
            ),
            const SizedBox(height: 12),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('Thêm ảnh ', style: TextStyle(fontSize: 14)),
                    Text(
                      '(Tối đa $_maxImages ảnh)',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 80,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      ...widget.images.asMap().entries.map((entry) {
                        return Container(
                          margin: const EdgeInsets.only(right: 8),
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(entry.value, width: 80, height: 80, fit: BoxFit.cover),
                              ),
                              Positioned(
                                top: 2,
                                right: 2,
                                child: GestureDetector(
                                  onTap: () => _removeImage(entry.key),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: Colors.black54,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.close, size: 16, color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      if (widget.images.length < _maxImages)
                        GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey[400]!),
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_photo_alternate, color: Colors.grey),
                                SizedBox(height: 4),
                                Text('Thêm ảnh', style: TextStyle(fontSize: 10, color: Colors.grey)),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: widget.isSubmitting ? null : widget.onSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: widget.isSubmitting
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),
                          SizedBox(width: 8),
                          Text('Đang gửi...'),
                        ],
                      )
                    : const Text('Gửi đánh giá'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
