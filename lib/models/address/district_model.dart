import 'package:freezed_annotation/freezed_annotation.dart';

part 'district_model.g.dart';
part 'district_model.freezed.dart';

@freezed 
class District with _$District {
  const factory District({
    @Default('') String code,
    @Default('') String name,
    @Default('') String parentCode,
  }) = _District;

  factory District.fromJson(Map<String, dynamic> json) => _$DistrictFromJson(json);
}