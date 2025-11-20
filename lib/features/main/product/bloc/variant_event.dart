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

  const factory VariantEvent.updateVariantImage({
    required int variantIndex,
    required File? image,
  }) = _UpdateVariantImage;

  const factory VariantEvent.submitVariants({
    required int productId,
  }) = _SubmitVariants;

  const factory VariantEvent.resetState() = _ResetVariantState;

  const factory VariantEvent.restoreTempVariants({
    required List<dynamic> tempVariants,
    required List<Map<String, dynamic>> tempAttributes,
  }) = _RestoreTempVariants;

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

  const factory VariantEvent.toggleVariantList({
    required bool show,
  }) = _ToggleVariantList;
}
