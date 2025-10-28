import 'dart:io';

abstract class VariantEvent {
  const VariantEvent();
}

// Chọn attribute cho slot (1 hoặc 2)
class SelectAttribute extends VariantEvent {
  final int attributeId;
  final String attributeName;
  final int slot; // 1 hoặc 2

  const SelectAttribute({
    required this.attributeId,
    required this.attributeName,
    required this.slot,
  });
}

// Thêm value mới cho attribute
class AddAttributeValue extends VariantEvent {
  final int attributeId;

  const AddAttributeValue(this.attributeId);
}

// Cập nhật text của 1 value
class UpdateAttributeValueText extends VariantEvent {
  final int attributeId;
  final int valueIndex;
  final String text;

  const UpdateAttributeValueText({
    required this.attributeId,
    required this.valueIndex,
    required this.text,
  });
}

// Cập nhật ảnh của 1 value
class UpdateAttributeValueImage extends VariantEvent {
  final int attributeId;
  final int valueIndex;
  final File? image;

  const UpdateAttributeValueImage({
    required this.attributeId,
    required this.valueIndex,
    required this.image,
  });
}

// Xóa 1 value
class RemoveAttributeValue extends VariantEvent {
  final int attributeId;
  final int valueIndex;

  const RemoveAttributeValue({
    required this.attributeId,
    required this.valueIndex,
  });
}

// Generate tất cả variants từ combinations
class GenerateVariants extends VariantEvent {
  final int productId;

  const GenerateVariants(this.productId);
}

// Cập nhật price của 1 variant
class UpdateVariantPrice extends VariantEvent {
  final int variantIndex;
  final int price;

  const UpdateVariantPrice({
    required this.variantIndex,
    required this.price,
  });
}

// Cập nhật amount của 1 variant
class UpdateVariantAmount extends VariantEvent {
  final int variantIndex;
  final int amount;

  const UpdateVariantAmount({
    required this.variantIndex,
    required this.amount,
  });
}

// Submit tất cả variants lên API
class SubmitVariants extends VariantEvent {
  final int productId;

  const SubmitVariants(this.productId);
}

// Reset toàn bộ state
class ResetVariantState extends VariantEvent {
  const ResetVariantState();
}
