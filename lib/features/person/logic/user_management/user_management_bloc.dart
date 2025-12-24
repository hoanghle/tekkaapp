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
  List<User> originalUserList = [];
  UserManagementBloc() : super(const UserManagementState.initial()) {
    on<_Started>(_handleStarted);
    on<_GetUsers>(_handleGetUsers);
    on<_UpdateProfile>(_handleUpdateProfile);
    on<_ChangeGender>(_handleChangeGender);
    on<_ActivateUser>(_handleActivateUser);
    on<_UnactivateUser>(_handleUnactivateUser);
    on<_ChooseRole>(_handleChooseRole);
    on<_ChangeRole>(_handleChangeRole);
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

  FutureOr<void> _handleGetUsers(
    _GetUsers event,
    Emitter<UserManagementState> emit,
  ) async {
    try {
      emit(const UserManagementState.loading());
      final List<User> users = await _userUsecases.getUserList(search: event.query);
      originalUserList = users;
      emit(UserManagementState.loaded(users: users));
    } catch (e) {
      print("Error at get users usecase: $e");
      emit(const UserManagementState.error(
          "There's something wrong. Please try again"));
    }
  }

  FutureOr<void> _handleActivateUser(
    _ActivateUser event,
    Emitter<UserManagementState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        final User? user = await _userUsecases.activateUser(event.id);
        if (user != null) {
          final updatedUsers = state.users.map((u) {
            if (u.id == event.id) {
              return u.copyWith(isActive: 1);
            }
            return u;
          }).toList();
          emit(loadedState.copyWith(message: "Cập nhật thành công!"));
          emit(loadedState.copyWith(
            users: updatedUsers,
            message: null,
          ));
        } else {
          emit(loadedState.copyWith(
              message: "Đã có lỗi xảy ra. Vui lòng thử lại!"));
        }
      }
    } catch (e) {
      print("Error at activate user usecase: $e");
      emit(const UserManagementState.error(
          "Đã có lỗi xảy ra. Vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleUnactivateUser(
    _UnactivateUser event,
    Emitter<UserManagementState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        final User? user = await _userUsecases.unactivateUser(event.id);
        if (user != null) {
          final updatedUsers = state.users.map((u) {
            if (u.id == event.id) {
              return u.copyWith(isActive: 0);
            }
            return u;
          }).toList();
          emit(loadedState.copyWith(message: "Cập nhật thành công!"));
          emit(loadedState.copyWith(
            users: updatedUsers,
            message: null,
          ));
        } else {
          emit(loadedState.copyWith(
              message: "Đã có lỗi xảy ra. Vui lòng thử lại!"));
        }
      }
    } catch (e) {
      print("Error at unactivate user usecase: $e");
      emit(const UserManagementState.error(
          "Đã có lỗi xảy ra. Vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleChooseRole(
    _ChooseRole event,
    Emitter<UserManagementState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(loadedState.copyWith(selectedRoleId: event.roleId));
      }
    } catch (e) {
      print("Error at choose role usecase: $e");
      emit(const UserManagementState.error(
          "There's something wrong. Please try again"));
    }
  }

  FutureOr<void> _handleChangeRole(
    _ChangeRole event,
    Emitter<UserManagementState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        final User? user =
            await _userUsecases.changeRole(event.id, event.roleId);
        if (user != null) {
          final updatedUsers = state.users.map((u) {
            if (u.id == event.id) {
              return u.copyWith(role: userRoleFromJson(event.roleId));
            }
            return u;
          }).toList();
          emit(loadedState.copyWith(message: "Cập nhật thành công!"));
          emit(loadedState.copyWith(
            users: updatedUsers,
            message: null,
          ));
        } else {
          emit(loadedState.copyWith(
              message: "Đã có lỗi xảy ra. Vui lòng thử lại!"));
        }
      }
    } catch (e) {
      print("Error at change role usecase: $e");
      emit(const UserManagementState.error(
          "Đã có lỗi xảy ra. Vui lòng thử lại!"));
    }
  }
}
