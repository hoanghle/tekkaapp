import 'package:freezed_annotation/freezed_annotation.dart';

part 'ward_model.g.dart';
part 'ward_model.freezed.dart';

@freezed
class Ward with _$Ward {
  const factory Ward({
    @Default('') String code,
    @Default('') String name,
  }) = _Ward;

  factory Ward.fromJson(Map<String, dynamic> json) => _$WardFromJson(json);
}