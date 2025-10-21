part of 'update_address_bloc.dart';

@freezed
class UpdateAddressEvent with _$UpdateAddressEvent {
  const factory UpdateAddressEvent.started() = _Started;
  const factory UpdateAddressEvent.getProvinces() = _GetProvinces;
  const factory UpdateAddressEvent.getDistricts(String provinceId) = _GetDistricts;
  const factory UpdateAddressEvent.getWards(String districtId) = _GetWards;
  const factory UpdateAddressEvent.updateAddress({
    required String name,
    required String phone,
    required String provinceCode,
    required String provinceName,
    required String districtCode,
    required String districtName,
    required String wardCode,
    required String wardName,
    required String detailedAddress,
    @Default(false) bool isDefaultAddress,
  }) = _UpdateAddress;
}