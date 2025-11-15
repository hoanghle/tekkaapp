part of 'update_address_bloc.dart';

@freezed
class UpdateAddressState with _$UpdateAddressState {
  const factory UpdateAddressState.initial() = Initial;
  const factory UpdateAddressState.loading() = Loading;
  const factory UpdateAddressState.loaded({
    @Default([]) List<Province> provinces,
    @Default([]) List<District> districts,
    @Default([]) List<Ward> wards,
    @Default(false) bool isSelectedDefault,
    @Default([]) List<UserAddress> listUserAddress,
    String? nameError,
    String? phoneError,
    String? addressError,
    String? provinceError,
    String? districtError,
    String? wardError,
    bool? isLoading,
    String? message,
  }) = Loaded;
  const factory UpdateAddressState.error(String errorMessage) = Error;

  const UpdateAddressState._();

  bool? get isLoading => mapOrNull(loaded: (value) => value.isLoading);
  String? get message => mapOrNull(loaded: (value) => value.message);
  List<Province> get provinces => mapOrNull(loaded: (value) => value.provinces) ?? [];
  List<District> get districts => mapOrNull(loaded: (value) => value.districts) ?? [];
  List<Ward> get wards => mapOrNull(loaded: (value) => value.wards) ?? [];
  bool get isSelectedDefault => mapOrNull(loaded: (value) => value.isSelectedDefault) ?? false;
  List<UserAddress> get listUserAddress => mapOrNull(loaded: (value) => value.listUserAddress) ?? [];
  String? get nameError => mapOrNull(loaded: (value) => value.nameError);
  String? get phoneError => mapOrNull(loaded: (value) => value.phoneError);
  String? get addressError => mapOrNull(loaded: (value) => value.addressError);
  String? get provinceError => mapOrNull(loaded: (value) => value.provinceError);
  String? get districtError => mapOrNull(loaded: (value) => value.districtError);
  String? get wardError => mapOrNull(loaded: (value) => value.wardError);
  String? get errorMessage => mapOrNull(error: (value) => value.errorMessage);
}
