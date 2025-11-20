part of 'variant_bloc.dart';


@freezed
class VariantState with _$VariantState {
  const factory VariantState.initial() = VariantInitial;

  const factory VariantState.loading({
    @Default({}) Map<int, List<AttributeValueInput>> attributeInputs,
    @Default({}) Map<int, int> attributeSlots,
    @Default({}) Map<int, String> attributeNames,
    @Default([]) List<Variant> generatedVariants,
  }) = VariantLoading;

  const factory VariantState.loaded({
    @Default({}) Map<int, List<AttributeValueInput>> attributeInputs,
    @Default({}) Map<int, int> attributeSlots,
    @Default({}) Map<int, String> attributeNames,
    @Default([]) List<Variant> generatedVariants,
    String? errorMessage,
    @Default(false) bool showVariantList,
  }) = VariantLoaded;

  const factory VariantState.error({
    @Default({}) Map<int, List<AttributeValueInput>> attributeInputs,
    @Default({}) Map<int, int> attributeSlots,
    @Default({}) Map<int, String> attributeNames,
    @Default([]) List<Variant> generatedVariants,
    required String errorMessage,
  }) = VariantError;

  const factory VariantState.success({
    @Default({}) Map<int, List<AttributeValueInput>> attributeInputs,
    @Default({}) Map<int, int> attributeSlots,
    @Default({}) Map<int, String> attributeNames,
    @Default([]) List<Variant> generatedVariants,
    required String message,
  }) = VariantSuccess;

  const factory VariantState.editLoaded({
    required List<Variant> variants,
    required List<Variant> initialVariants,
    @Default(false) bool hasUnsavedChanges,
    String? errorMessage,
  }) = VariantEditLoaded;

  const factory VariantState.editSaving({
    required List<Variant> variants,
  }) = VariantEditSaving;
}
