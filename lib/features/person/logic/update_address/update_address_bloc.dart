import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/models/address/district_model.dart';
import 'package:tekka_flutter_project/models/address/province_model.dart';
import 'package:tekka_flutter_project/models/address/ward_model.dart';
import 'package:tekka_flutter_project/usecases/user_usecase.dart';

part 'update_address_event.dart';
part 'update_address_state.dart';
part 'update_address_bloc.freezed.dart';

class UpdateAddressBloc extends Bloc<UpdateAddressEvent, UpdateAddressState> {
  final UserUsecases _userUsecases = UserUsecases();
  UpdateAddressBloc() : super(const UpdateAddressState.initial()) {
    on<_GetProvinces>(_handleGetProvinces);
    on<_GetDistricts>(_handleGetDistricts);
    on<_GetWards>(_handleGetWards);
  }

  FutureOr<void> _handleGetProvinces(
    _GetProvinces event,
    Emitter<UpdateAddressState> emit,
  ) async {
    try {
      final List<Province> provinces = await _userUsecases.getAllProvinces();
      if (provinces.isEmpty) {
        emit(const UpdateAddressState.loaded(
            message: "Tải danh sách Tỉnh/Thành phố thất bại!"));
        emit(const UpdateAddressState.loaded(message: null));
      } else {
        emit(UpdateAddressState.loaded(provinces: provinces));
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
      final List<District> districts =
          await _userUsecases.getAllDistrict(event.provinceId);
      if (districts.isEmpty) {
        emit(const UpdateAddressState.loaded(
            message: "Tải danh sách Quận/Huyện thất bại!"));
        emit(const UpdateAddressState.loaded(message: null));
      } else {
        emit(UpdateAddressState.loaded(districts: districts));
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
      final List<Ward> wards = await _userUsecases.getAllWards(event.districtId);
      if (wards.isEmpty) {
        emit(const UpdateAddressState.loaded(
            message: "Tải danh sách Xã/Phuong thất bại!"));
        emit(const UpdateAddressState.loaded(message: null));
      } else {
        emit(UpdateAddressState.loaded(wards: wards));
      }
    } catch (e) {
      print("Error at get provinces bloc: $e");
      emit(const UpdateAddressState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }
}
