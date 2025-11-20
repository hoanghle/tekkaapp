import 'dart:io';

/// Model tạm để quản lý input của user khi tạo variant
class AttributeValueInput {
  String text;
  File? image;

  AttributeValueInput({
    this.text = '',
    this.image,
  });

  AttributeValueInput copyWith({
    String? text,
    File? image,
  }) {
    return AttributeValueInput(
      text: text ?? this.text,
      image: image ?? this.image,
    );
  }

  @override
  String toString() => 'AttributeValueInput(text: $text, hasImage: ${image != null})';
}
