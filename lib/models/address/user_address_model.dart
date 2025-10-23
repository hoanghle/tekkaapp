import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_address_model.g.dart';
part 'user_address_model.freezed.dart';

@freezed 
class UserAddress with _$UserAddress {
  const factory UserAddress({
    @JsonKey(name: 'id') @Default(0) int id,
    @JsonKey(name: 'userId') @Default(0) int userId,
    @JsonKey(name: 'receiverName') @Default('') String receiverName,
    @JsonKey(name: 'receiverPhone') @Default('') String receiverPhone,
    @JsonKey(name: 'receiverAddressDetailed') @Default('') String receiverAddress,
    @JsonKey(name: 'wardCode') @Default('') String wardCode,
    @JsonKey(name: 'wardName') @Default('') String wardName,
    @JsonKey(name: 'districtCode') @Default('') String districtCode,
    @JsonKey(name: 'districtName') @Default('') String districtName,
    @JsonKey(name: 'provinceCode') @Default('') String provinceCode,
    @JsonKey(name: 'provinceName') @Default('') String provinceName,
    @JsonKey(name: 'isDefault') @Default(0) int isDefault,
  }) = _UserAddress;

  factory UserAddress.fromJson(Map<String, dynamic> json) => _$UserAddressFromJson(json);
}