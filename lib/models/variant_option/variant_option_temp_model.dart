import 'package:freezed_annotation/freezed_annotation.dart';

part 'variant_option_temp_model.freezed.dart';
part 'variant_option_temp_model.g.dart';

@freezed
class VariantOptionTemp with _$VariantOptionTemp {
  const factory VariantOptionTemp({
    @JsonKey(name: "attribute_id") required int attributeId,
    @JsonKey(name: "value") required String value,
  }) = _VariantOptionTemp;

  factory VariantOptionTemp.fromJson(Map<String, dynamic> json) =>
      _$VariantOptionTempFromJson(json);
}