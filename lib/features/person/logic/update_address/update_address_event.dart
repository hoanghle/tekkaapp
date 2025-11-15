part of 'update_address_bloc.dart';

@freezed
class UpdateAddressEvent with _$UpdateAddressEvent {
  const factory UpdateAddressEvent.started() = _Started;
  const factory UpdateAddressEvent.getProvinces() = _GetProvinces;
  const factory UpdateAddressEvent.getDistricts(String provinceId) = _GetDistricts;
  const factory UpdateAddressEvent.getWards(String districtId) = _GetWards;
  const factory UpdateAddressEvent.chooseProvince(Province province) = _ChooseProvince;
  const factory UpdateAddressEvent.chooseDistrict(District district) = _ChooseDistrict;
  const factory UpdateAddressEvent.chooseWard(Ward ward) = _ChooseWard;
  const factory UpdateAddressEvent.toggleDefaultAddress(bool value) = _ToggleDefaultAddress;
  const factory UpdateAddressEvent.getAllUserAddress(int userId) = _GetAllUserAddress;
  const factory UpdateAddressEvent.createAddress({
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
  }) = _CreateAddress;
  const factory UpdateAddressEvent.updateAddress({
    required int addressId,
    String? name,
    String? phone,
    String? provinceCode,
    String? provinceName,
    String? districtCode,
    String? districtName,
    String? wardCode,
    String? wardName,
    String? detailedAddress,
    bool? isDefaultAddress,
  }) = _UpdateAddress;
  const factory UpdateAddressEvent.deleteAddress(int addressId) = _DeleteAddress;
  const factory UpdateAddressEvent.getAddress() = _GetAddress;
  const factory UpdateAddressEvent.reset() = _Reset;
}