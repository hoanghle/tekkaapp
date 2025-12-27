import 'package:freezed_annotation/freezed_annotation.dart';

part 'banner_model.g.dart';
part 'banner_model.freezed.dart';

@freezed
class BannerModel with _$BannerModel {
  const factory BannerModel({
    @JsonKey(name: "id") @Default(0) int id,
    @JsonKey(name: "title") @Default("") String title,
    @JsonKey(name: "image_url") @Default("") String imageUrl,
    @JsonKey(name: "type") @Default("none") String type,
    @JsonKey(name: "link_value") String? linkValue,
    @JsonKey(name: "link_display_name") String? linkDisplayName,
    @JsonKey(name: "display_order") @Default(0) int displayOrder,
  }) = _BannerModel;

  factory BannerModel.fromJson(Map<String, dynamic> json) => _$BannerModelFromJson(json);
}
