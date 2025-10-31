part of 'variant_bloc.dart';

@freezed
class VariantEvent with _$VariantEvent {
  const factory VariantEvent.selectAttribute({
    required int attributeId,
    required String attributeName,
    required int slot, // 1 hoặc 2
  }) = _SelectAttribute;

  const factory VariantEvent.addAttributeValue({
    required int attributeId,
  }) = _AddAttributeValue;

  const factory VariantEvent.updateAttributeValueText({
    required int attributeId,
    required int valueIndex,
    required String text,
  }) = _UpdateAttributeValueText;

  const factory VariantEvent.updateAttributeValueImage({
    required int attributeId,
    required int valueIndex,
    required File? image,
  }) = _UpdateAttributeValueImage;

  const factory VariantEvent.removeAttributeValue({
    required int attributeId,
    required int valueIndex,
  }) = _RemoveAttributeValue;

  const factory VariantEvent.generateVariants({
    required int productId,
  }) = _GenerateVariants;

  const factory VariantEvent.updateVariantPrice({
    required int variantIndex,
    required int price,
  }) = _UpdateVariantPrice;

  const factory VariantEvent.updateVariantAmount({
    required int variantIndex,
    required int amount,
  }) = _UpdateVariantAmount;

  const factory VariantEvent.submitVariants({
    required int productId,
  }) = _SubmitVariants;

  const factory VariantEvent.resetState() = _ResetVariantState;

  // Edit existing variants
  const factory VariantEvent.loadExistingVariants({
    required List<Variant> variants,
  }) = _LoadExistingVariants;

  const factory VariantEvent.updateExistingVariantPrice({
    required int variantId,
    required int price,
  }) = _UpdateExistingVariantPrice;

  const factory VariantEvent.updateExistingVariantAmount({
    required int variantId,
    required int amount,
  }) = _UpdateExistingVariantAmount;

  const factory VariantEvent.updateExistingVariantOption({
    required int variantId,
    required int optionIndex,
    required String value,
  }) = _UpdateExistingVariantOption;

  const factory VariantEvent.updateExistingVariantImage({
    required int variantId,
    required File? image,
  }) = _UpdateExistingVariantImage;

  const factory VariantEvent.saveExistingVariants({
    required int productId,
  }) = _SaveExistingVariants;
}

// import 'dart:io';
//
// abstract class VariantEvent {
//   const VariantEvent();
// }
//
// // Chọn attribute cho slot (1 hoặc 2)
// class SelectAttribute extends VariantEvent {
//   final int attributeId;
//   final String attributeName;
//   final int slot; // 1 hoặc 2
//
//   const SelectAttribute({
//     required this.attributeId,
//     required this.attributeName,
//     required this.slot,
//   });
// }
//
// // Thêm value mới cho attribute
// class AddAttributeValue extends VariantEvent {
//   final int attributeId;
//
//   const AddAttributeValue(this.attributeId);
// }
//
// // Cập nhật text của 1 value
// class UpdateAttributeValueText extends VariantEvent {
//   final int attributeId;
//   final int valueIndex;
//   final String text;
//
//   const UpdateAttributeValueText({
//     required this.attributeId,
//     required this.valueIndex,
//     required this.text,
//   });
// }
//
// // Cập nhật ảnh của 1 value
// class UpdateAttributeValueImage extends VariantEvent {
//   final int attributeId;
//   final int valueIndex;
//   final File? image;
//
//   const UpdateAttributeValueImage({
//     required this.attributeId,
//     required this.valueIndex,
//     required this.image,
//   });
// }
//
// // Xóa 1 value
// class RemoveAttributeValue extends VariantEvent {
//   final int attributeId;
//   final int valueIndex;
//
//   const RemoveAttributeValue({
//     required this.attributeId,
//     required this.valueIndex,
//   });
// }
//
// // Generate tất cả variants từ combinations
// class GenerateVariants extends VariantEvent {
//   final int productId;
//
//   const GenerateVariants(this.productId);
// }
//
// // Cập nhật price của 1 variant
// class UpdateVariantPrice extends VariantEvent {
//   final int variantIndex;
//   final int price;
//
//   const UpdateVariantPrice({
//     required this.variantIndex,
//     required this.price,
//   });
// }
//
// // Cập nhật amount của 1 variant
// class UpdateVariantAmount extends VariantEvent {
//   final int variantIndex;
//   final int amount;
//
//   const UpdateVariantAmount({
//     required this.variantIndex,
//     required this.amount,
//   });
// }
//
// // Submit tất cả variants lên API
// class SubmitVariants extends VariantEvent {
//   final int productId;
//
//   const SubmitVariants(this.productId);
// }
//
// // Reset toàn bộ state
// class ResetVariantState extends VariantEvent {
//   const ResetVariantState();
// }
