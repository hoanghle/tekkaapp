part of 'update_address_bloc.dart';

@freezed
class UpdateAddressState with _$UpdateAddressState {
  const factory UpdateAddressState.initial() = Initial;
  const factory UpdateAddressState.loaded({
    @Default([]) List<Province> provinces,
    @Default([]) List<District> districts,
    @Default([]) List<Ward> wards,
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
  String? get errorMessage => mapOrNull(error: (value) => value.errorMessage);
}
