import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../models/product/attribute_value_input.dart';
import '../../../../models/variants/variant_model.dart';

part 'variant_state.freezed.dart';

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
}
