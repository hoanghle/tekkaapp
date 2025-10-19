import 'dart:async';
import 'dart:core';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/core/constants/regexes.dart';
import 'package:tekka_flutter_project/models/user/user_model.dart';
import 'package:tekka_flutter_project/usecases/user_usecase.dart';

part 'user_management_event.dart';
part 'user_management_state.dart';
part 'user_management_bloc.freezed.dart';

class UserManagementBloc
    extends Bloc<UserManagementEvent, UserManagementState> {
  final UserUsecases _userUsecases = UserUsecases();
  UserManagementBloc() : super(const UserManagementState.initial()) {
    on<_Started>(_handleStarted);
    on<_UpdateProfile>(_handleUpdateProfile);
    on<_ChangeGender>(_handleChangeGender);
  }

  FutureOr<void> _handleStarted(
    _Started event,
    Emitter<UserManagementState> emit,
  ) async {
    final int userGender = event.currentUser.gender;
    emit(UserManagementState.loaded(selectedGender: userGender));
  }

  FutureOr<void> _handleUpdateProfile(
    _UpdateProfile event,
    Emitter<UserManagementState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        String? phoneNumberError;
        print("phone number: ${event.phoneNumber}");
        if (event.phoneNumber != null &&
            !AppRegex.phoneRegex.hasMatch(event.phoneNumber!)) {
          phoneNumberError = "Số điện thoại không đúng định dạng!";
        }
        final bool isValid = phoneNumberError == null;
        if (!isValid) {
          emit(loadedState.copyWith(
            phoneNumberError: phoneNumberError,
          ));
        } else {
          emit(loadedState.copyWith(isLoading: true));
          final bool isUpdateSuccess = await _userUsecases.updateUserProfile(
            userId: event.userId,
            userName: event.userName,
            phoneNumber: event.phoneNumber,
            gender: event.gender,
          );
          if (isUpdateSuccess) {
            emit(loadedState.copyWith(
              message: "Cập nhật thông tin thành công!",
              isLoading: false,
            ));
            emit(loadedState.copyWith(message: null, isLoading: false));
          } else {
            emit(loadedState.copyWith(
                message: "Đã có lỗi xảy ra, vui lòng thử lại!"));
            emit(loadedState.copyWith(message: null, isLoading: false));
          }
        }
      }
    } catch (e) {
      print("Error at update profile usecase: $e");
      emit(const UserManagementState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
      emit(const UserManagementState.loaded());
    }
  }

  FutureOr<void> _handleChangeGender(
    _ChangeGender event,
    Emitter<UserManagementState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(loadedState.copyWith(selectedGender: event.value));
      }
    } catch (e) {
      print("Error at change gender usecase: $e");
      emit(const UserManagementState.error(
          "There's something wrong. Please try again"));
    }
  }
}
