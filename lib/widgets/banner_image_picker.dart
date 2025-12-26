import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/constants/ui_values.dart';

class BannerImagePicker extends StatelessWidget {
  final String? imageUrl;
  final Function(File) onImageSelected;
  final double? width;
  final double height;

  const BannerImagePicker({
    Key? key,
    this.imageUrl,
    required this.onImageSelected,
    this.width,
    this.height = 160,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final picker = ImagePicker();
        final image = await picker.pickImage(source: ImageSource.gallery);
        if (image != null) {
          onImageSelected(File(image.path));
        }
      },
      child: Container(
        width: width ?? double.infinity,
        height: height,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColor.primaryColor, width: 2),
        ),
        child: imageUrl != null && imageUrl!.isNotEmpty
            ? ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: _buildImage(),
              )
            : const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate,
                    size: 48,
                    color: AppColor.primaryColor,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Chọn ảnh banner',
                    style: TextStyle(
                      color: AppColor.primaryColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildImage() {
    // Nếu là file local (bắt đầu bằng /)
    if (imageUrl!.startsWith('/')) {
      return Image.file(
        File(imageUrl!),
        width: double.infinity,
        height: height,
        fit: BoxFit.cover,
      );
    }
    // Nếu là URL từ network
    return Image.network(
      imageUrl!,
      width: double.infinity,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Center(
          child: Icon(
            Icons.broken_image,
            size: 48,
            color: Colors.grey,
          ),
        );
      },
    );
  }
}
