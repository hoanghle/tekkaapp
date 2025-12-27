import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_update_status_response.freezed.dart';
part 'product_update_status_response.g.dart';

@freezed 
class ProductUpdateStatusResponse with _$ProductUpdateStatusResponse {
  const factory ProductUpdateStatusResponse({
    @JsonKey(name: 'success') @Default(false) bool success,
    @JsonKey(name: 'message') @Default('') String message,
  }) = _ProductUpdateStatusResponse;

  factory ProductUpdateStatusResponse.fromJson(Map<String, dynamic> json) => _$ProductUpdateStatusResponseFromJson(json);
}