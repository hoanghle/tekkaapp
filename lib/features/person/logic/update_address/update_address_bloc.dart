import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/core/constants/regexes.dart';
import 'package:tekka_flutter_project/core/services/session_data.dart';
import 'package:tekka_flutter_project/models/address/district_model.dart';
import 'package:tekka_flutter_project/models/address/province_model.dart';
import 'package:tekka_flutter_project/models/address/user_address_model.dart';
import 'package:tekka_flutter_project/models/address/ward_model.dart';
import 'package:tekka_flutter_project/usecases/user_usecase.dart';

part 'update_address_event.dart';
part 'update_address_state.dart';
part 'update_address_bloc.freezed.dart';

class UpdateAddressBloc extends Bloc<UpdateAddressEvent, UpdateAddressState> {
  final UserUsecases _userUsecases = UserUsecases();
  List<UserAddress> userAddresses = [];

  UpdateAddressBloc() : super(const UpdateAddressState.initial()) {
    on<_Started>(_handleStarted);
    on<_GetProvinces>(_handleGetProvinces);
    on<_GetDistricts>(_handleGetDistricts);
    on<_GetWards>(_handleGetWards);
    on<_ChooseProvince>(_handleChooseProvince);
    on<_ChooseDistrict>(_handleChooseDistrict);
    on<_ToggleDefaultAddress>(_handleToggleDefaultAddress);
    on<_GetAllUserAddress>(_handleGetAllUserAddress);
    on<_CreateAddress>(_handleCreateAddress);
    on<_GetAddress>(_handleGetAddress);
    on<_UpdateAddress>(_handleUpdateAddress);
    on<_DeleteAddress>(_handleDeleteAddress);
    on<_Reset>(_handleReset);
  }

  FutureOr<void> _handleStarted(
    _Started event,
    Emitter<UpdateAddressState> emit,
  ) async {
    try {} catch (e) {
      print("Error at started event : $e");
      emit(const UpdateAddressState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleGetProvinces(
    _GetProvinces event,
    Emitter<UpdateAddressState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        final List<Province> provinces = await _userUsecases.getAllProvinces();
        if (provinces.isEmpty) {
          emit(loadedState.copyWith(
              message: "Tải danh sách Tỉnh/Thành phố thất bại!"));
          emit(loadedState.copyWith(message: null));
        } else {
          emit(loadedState.copyWith(provinces: provinces));
        }
      }
    } catch (e) {
      print("Error at get provinces bloc: $e");
      emit(const UpdateAddressState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleGetDistricts(
    _GetDistricts event,
    Emitter<UpdateAddressState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        final List<District> districts =
            await _userUsecases.getAllDistrict(event.provinceId);
        if (districts.isEmpty) {
          emit(loadedState.copyWith(
              message: "Tải danh sách Quận/Huyện thất bại!"));
          emit(loadedState.copyWith(message: null));
        } else {
          emit(loadedState.copyWith(districts: districts));
        }
      }
    } catch (e) {
      print("Error at get districts bloc: $e");
      emit(const UpdateAddressState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleGetWards(
    _GetWards event,
    Emitter<UpdateAddressState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        final List<Ward> wards =
            await _userUsecases.getAllWards(event.districtId);
        if (wards.isEmpty) {
          emit(loadedState.copyWith(
              message: "Tải danh sách Xã/Phường thất bại!"));
          emit(loadedState.copyWith(message: null));
        } else {
          emit(loadedState.copyWith(wards: wards));
        }
      }
    } catch (e) {
      print("Error at get provinces bloc: $e");
      emit(const UpdateAddressState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleChooseProvince(
    _ChooseProvince event,
    Emitter<UpdateAddressState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        final List<District> districts =
            await _userUsecases.getAllDistrict(event.province.code);
        if (districts.isEmpty) {
          emit(loadedState.copyWith(message: "Tải danh sách thất bại!"));
          emit(loadedState.copyWith(message: null));
        } else {
          emit(loadedState.copyWith(districts: districts));
        }
      }
    } catch (e) {
      print("Error at choose provinces bloc: $e");
      emit(const UpdateAddressState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleChooseDistrict(
    _ChooseDistrict event,
    Emitter<UpdateAddressState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        final List<Ward> wards =
            await _userUsecases.getAllWards(event.district.code);
        if (wards.isEmpty) {
          emit(loadedState.copyWith(message: "Tải danh sách thất bại!"));
          emit(loadedState.copyWith(message: null));
        } else {
          emit(loadedState.copyWith(wards: wards));
        }
      }
    } catch (e) {
      print("Error at choose district bloc: $e");
      emit(const UpdateAddressState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleToggleDefaultAddress(
    _ToggleDefaultAddress event,
    Emitter<UpdateAddressState> emit,
  ) async {
    if (state is Loaded) {
      final loadedState = state as Loaded;
      emit(loadedState.copyWith(isSelectedDefault: event.value));
    }
  }

  FutureOr<void> _handleGetAllUserAddress(
    _GetAllUserAddress event,
    Emitter<UpdateAddressState> emit,
  ) async {
    try {
      emit(const UpdateAddressState.initial());
      final List<UserAddress> listUserAddress =
          await _userUsecases.getUserAddress(event.userId);
      userAddresses = listUserAddress;
      emit(UpdateAddressState.loaded(listUserAddress: listUserAddress));
    } catch (e) {
      print("Error at get all user address bloc: $e");
      emit(
          const UpdateAddressState.error("Đã có lỗi xảy ra, vui lòng thử lại"));
    }
  }

  FutureOr<void> _handleCreateAddress(
    _CreateAddress event,
    Emitter<UpdateAddressState> emit,
  ) async {
    try {
      String? fullNameError;
      String? phoneError;
      String? addressError;
      String? provinceError;
      String? districtError;
      String? wardError;
      if (event.name.isEmpty) {
        fullNameError = "Vui lòng không bỏ trống!";
      }
      if (event.phone.isEmpty) {
        phoneError = "Vui lòng không bỏ trống!";
      } else if (!AppRegex.phoneRegex.hasMatch(event.phone.trim())) {
        phoneError = "Số điện thoại không đúng định dạng";
      }
      if (event.detailedAddress.isEmpty) {
        addressError = "Vui lòng không bỏ trống!";
      }
      if (event.provinceCode.isEmpty) {
        provinceError = "Vui lòng không bỏ trống!";
      }
      if (event.districtCode.isEmpty) {
        districtError = "Vui lòng không bỏ trống!";
      }
      if (event.wardCode.isEmpty) {
        wardError = "Vui lòng không bỏ trống!";
      }
      final bool isValid = fullNameError == null &&
          phoneError == null &&
          addressError == null &&
          provinceError == null &&
          districtError == null &&
          wardError == null;
      if (!isValid) {
        emit(UpdateAddressState.loaded(
          nameError: fullNameError,
          phoneError: phoneError,
          addressError: addressError,
          provinceError: provinceError,
          districtError: districtError,
          wardError: wardError,
        ));
      } else {
        emit(const UpdateAddressState.loading());
        final bool isCreateSuccess = await _userUsecases.createNewAddress(
          userId: SessionData.mine?.id ?? 0,
          receiverName: event.name,
          receiverPhone: event.phone,
          receiverAddressDetailed: event.detailedAddress,
          provinceCode: event.provinceCode,
          provinceName: event.provinceName,
          districtCode: event.districtCode,
          districtName: event.districtName,
          wardCode: event.wardCode,
          wardName: event.wardName,
          isDefault: event.isDefaultAddress == true ? 1 : 0,
        );
        if (isCreateSuccess) {
          emit(const UpdateAddressState.loaded(
              message: "Thêm địa chỉ thành công!"));
          emit(const UpdateAddressState.loaded(message: null));
          add(UpdateAddressEvent.getAllUserAddress(SessionData.mine?.id ?? 0));
        } else {
          emit(const UpdateAddressState.error(
              "Đã có lỗi xảy ra, vui lòng thử lại!"));
        }
      }
    } catch (e) {
      print("Error at create address bloc: $e");
      emit(
          const UpdateAddressState.error("Đã có lỗi xảy ra, vui lòng thử lại"));
    }
  }

  FutureOr<void> _handleGetAddress(
    _GetAddress event,
    Emitter<UpdateAddressState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        final provinces = await _userUsecases.getAllProvinces();
        final district =
            await _userUsecases.getAllDistrict(provinces.first.code);
        final ward = await _userUsecases.getAllWards(district.first.code);
        emit(loadedState.copyWith(
          provinces: provinces,
          districts: district,
          wards: ward,
        ));
      }
    } catch (e) {
      print("Error at get address bloc: $e");
      emit(
          const UpdateAddressState.error("Đã có lỗi xảy ra, vui lòng thử lại"));
    }
  }

  FutureOr<void> _handleUpdateAddress(
    _UpdateAddress event,
    Emitter<UpdateAddressState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        String? fullNameError;
        String? phoneError;
        String? addressError;
        String? provinceError;
        String? districtError;
        String? wardError;
        if (event.name != null && event.name!.isEmpty) {
          fullNameError = "Vui lòng không bỏ trống!";
        }
        if (event.phone != null && event.phone!.isEmpty) {
          phoneError = "Vui lòng không bỏ trống!";
        } else if (!AppRegex.phoneRegex.hasMatch(event.phone!.trim())) {
          phoneError = "Số điện thoại không đúng định dạng";
        }
        if (event.detailedAddress != null && event.detailedAddress!.isEmpty) {
          addressError = "Vui lòng không bỏ trống!";
        }
        if (event.provinceName != null && event.provinceName!.isEmpty) {
          provinceError = "Vui lòng không bỏ trống!";
        }
        if (event.districtName != null && event.districtName!.isEmpty) {
          districtError = "Vui lòng không bỏ trống!";
        }
        if (event.wardName != null && event.wardName!.isEmpty) {
          wardError = "Vui lòng không bỏ trống!";
        }
        final bool isValid = fullNameError == null &&
            phoneError == null &&
            addressError == null &&
            provinceError == null &&
            districtError == null &&
            wardError == null;
        if (!isValid) {
          emit(loadedState.copyWith(
            nameError: fullNameError,
            phoneError: phoneError,
            addressError: addressError,
            provinceError: provinceError,
            districtError: districtError,
            wardError: wardError,
          ));
        } else {
          emit(const UpdateAddressState.loading());
          final UserAddress? newUserAddressUpdated =
              await _userUsecases.updateAddress(
            event.addressId,
            receiverName: event.name,
            receiverPhone: event.phone,
            receiverAddressDetailed: event.detailedAddress,
            provinceCode: event.provinceCode,
            provinceName: event.provinceName,
            districtCode: event.districtCode,
            districtName: event.districtName,
            wardCode: event.wardCode,
            wardName: event.wardName,
            isDefault: event.isDefaultAddress == true ? 1 : 0,
          );
          if (newUserAddressUpdated != null) {
            final updatedUserAddress = loadedState.listUserAddress.map((ua) {
              if (ua.id == event.addressId) {
                return ua.copyWith(
                  receiverName: newUserAddressUpdated.receiverName,
                  receiverPhone: newUserAddressUpdated.receiverPhone,
                  receiverAddress: newUserAddressUpdated.receiverAddress,
                  provinceCode: newUserAddressUpdated.provinceCode,
                  provinceName: newUserAddressUpdated.provinceName,
                  districtCode: newUserAddressUpdated.districtCode,
                  districtName: newUserAddressUpdated.districtName,
                  wardCode: newUserAddressUpdated.wardCode,
                  wardName: newUserAddressUpdated.wardName,
                  isDefault: newUserAddressUpdated.isDefault,
                );
              }
              return ua;
            }).toList();
            userAddresses = updatedUserAddress;
            emit(loadedState.copyWith(
              listUserAddress: updatedUserAddress,
              message: "Cập nhật điểm giao hàng thành công!",
            ));
            emit(loadedState.copyWith(
              listUserAddress: updatedUserAddress,
              message: null,
            ));
          } else {
            emit(loadedState.copyWith(
                message: "Cập nhật điểm giao hàng thất bại. Vui lòng thử lại"));
            emit(loadedState.copyWith(message: null));
          }
        }
      }
    } catch (e) {
      print("Error at update user address bloc: $e");
      emit(
          const UpdateAddressState.error("Đã có lỗi xảy ra, vui lòng thử lại"));
    }
  }

  FutureOr<void> _handleDeleteAddress(
    _DeleteAddress event,
    Emitter<UpdateAddressState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(const UpdateAddressState.loading());
        final bool isDeleteSuccess = await _userUsecases.deleteAddress(
          event.addressId,
        );
        if (isDeleteSuccess) {
          final updatedUserAddress = loadedState.listUserAddress
              .where((ua) => ua.id != event.addressId)
              .toList();
          userAddresses = updatedUserAddress;
          emit(loadedState.copyWith(
            listUserAddress: updatedUserAddress,
            message: "Xóa điểm giao hàng thành công",
          ));
          emit(loadedState.copyWith(
            listUserAddress: updatedUserAddress,
            message: null,
          ));
        } else {
          emit(loadedState.copyWith(
              message: "Xóa điểm giao hàng thất bại. Vui lòng thử lại"));
          emit(loadedState.copyWith(message: null));
        }
      }
    } catch (e) {
      print("Error at delete user address bloc: $e");
      emit(
          const UpdateAddressState.error("Đã có lỗi xảy ra, vui lòng thử lại"));
    }
  }

  FutureOr<void> _handleReset(
    _Reset event,
    Emitter<UpdateAddressState> emit,
  ) async {
    emit(UpdateAddressState.loaded(listUserAddress: userAddresses));
  }
}
