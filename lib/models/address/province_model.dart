import 'package:freezed_annotation/freezed_annotation.dart';

part 'province_model.g.dart';
part 'province_model.freezed.dart';

@freezed 
class Province with _$Province {
  const factory Province({
    @Default('') String code,
    @Default('') String name,
  }) = _Province;

  factory Province.fromJson(Map<String, dynamic> json) => _$ProvinceFromJson(json);
}