import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/models/noti/notification.dart';
import 'package:tekka_flutter_project/models/user/user_model.dart';
import 'package:tekka_flutter_project/usecases/noti_usecase.dart';
import 'package:tekka_flutter_project/usecases/user_usecase.dart';

part 'noti_management_event.dart';
part 'noti_management_state.dart';
part 'noti_management_bloc.freezed.dart';

class NotiManagementBloc
    extends Bloc<NotiManagementEvent, NotiManagementState> {
  final NotiUsecases _notiUsecases = NotiUsecases();
  final UserUsecases _userUsecases = UserUsecases();

  NotiManagementBloc() : super(const NotiManagementState.initial()) {
    on<_Started>(_handleStarted);
    on<_LoadSystemNotis>(_handleLoadSystemNotis);
    on<_CheckSendAllUser>(_handleCheckSendAllUser);
    on<_GetAllUsers>(_handleGetAllUsers);
    on<_UpdateNewSelectedUserIdsList>(_handleUpdateNewSelectedUserIdsList);
    on<_CreateNoti>(_handleCreateNoti);
    on<_ClearError>(_handleClearError);
    on<_UpdateNotiStatus>(_handleUpdateNotiStatus);
  }

  FutureOr<void> _handleStarted(
    _Started event,
    Emitter<NotiManagementState> emit,
  ) async {
    try {
      emit(const NotiManagementState.loading());
      final List<Notification> adminNotiList =
          await _notiUsecases.getAdminSystemNotis();
      emit(NotiManagementState.loaded(listNoti: adminNotiList));
    } catch (e) {
      print("Error at _handleStarted: $e");
      emit(const NotiManagementState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleLoadSystemNotis(
    _LoadSystemNotis event,
    Emitter<NotiManagementState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(const NotiManagementState.loading());
        final List<Notification> adminNotiList =
            await _notiUsecases.getAdminSystemNotis(search: event.search);
        emit(loadedState.copyWith(listNoti: adminNotiList));
      }
    } catch (e) {
      print("Error at _handleLoadSystemNotis: $e");
      emit(const NotiManagementState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleCheckSendAllUser(
    _CheckSendAllUser event,
    Emitter<NotiManagementState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(loadedState.copyWith(isSendAllUser: event.isSendAll));
      }
    } catch (e) {
      print("Error at _handleCheckSendAllUser: $e");
      emit(const NotiManagementState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleGetAllUsers(
    _GetAllUsers event,
    Emitter<NotiManagementState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(const NotiManagementState.loading());
        final List<User> allUsers = await _userUsecases.getUserList();
        emit(loadedState.copyWith(allUsers: allUsers));
      }
    } catch (e) {
      print("Error at _handleGetAllUsers: $e");
      emit(const NotiManagementState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleUpdateNewSelectedUserIdsList(
    _UpdateNewSelectedUserIdsList event,
    Emitter<NotiManagementState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(loadedState.copyWith(selectedUserIds: event.selectedUserIds));
      }
    } catch (e) {
      print("Error at _handleUpdateNewSelectedUserIdsList: $e");
      emit(const NotiManagementState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleCreateNoti(
    _CreateNoti event,
    Emitter<NotiManagementState> emit,
  ) async {
    String? titleError;
    String? contentError;
    String? recipientError;
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(loadedState.copyWith(isLoading: true));
        if (event.title.isEmpty) {
          titleError = "Tiêu đề không được để trống!";
        }
        if (event.content.isEmpty) {
          contentError = "Nội dung không được để trống!";
        }
        if (event.isSendAllUser == false && event.recipientIds.isEmpty) {
          recipientError = "Cần phải có danh sách người nhận!";
        }
        final bool isValid = titleError == null &&
            contentError == null &&
            recipientError == null;
        if (!isValid) {
          emit(loadedState.copyWith(
            titleError: titleError,
            contentError: contentError,
            recipientError: recipientError,
            isLoading: false,
          ));
        } else {
          final Notification? newNoti =
              await _notiUsecases.createSystemNotification(
            title: event.title,
            content: event.content,
            isGlobal: event.isSendAllUser,
            recipientIds: event.isSendAllUser ? null : event.recipientIds,
          );
          if (newNoti != null) {
            final List<Notification> updatedNotiList = [
              newNoti,
              ...loadedState.listNoti,
            ];
            emit(loadedState.copyWith(
              listNoti: updatedNotiList,
              isLoading: false,
              isSuccess: true,
            ));
            emit(loadedState.copyWith(
              listNoti: updatedNotiList,
              isLoading: false,
              isSuccess: false,
            ));
          } else {
            emit(loadedState.copyWith(
                message: "Tạo thông báo thất bại, vui lòng thử lại!"));
            emit(loadedState.copyWith(isLoading: false, message: ""));
          }
        }
      }
    } catch (e) {
      print("Error at _handleCreateNoti: $e");
      emit(const NotiManagementState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleClearError(
    _ClearError event,
    Emitter<NotiManagementState> emit,
  ) async {
    if (state is Loaded) {
      final loadedState = state as Loaded;
      emit(loadedState.copyWith(
        titleError: null,
        contentError: null,
        recipientError: null,
        selectedUserIds: [],
      ));
    }
  }

  FutureOr<void> _handleUpdateNotiStatus(
    _UpdateNotiStatus event,
    Emitter<NotiManagementState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        final bool isSuccess = await _notiUsecases.updateNotificationStatus(
          notiId: event.notiId,
          isActive: event.isActive,
        );
        if (isSuccess) {
          final List<Notification> updatedNotiList =
              loadedState.listNoti.map((noti) {
            if (noti.id == event.notiId) {
              return noti.copyWith(isActive: event.isActive);
            }
            return noti;
          }).toList();
          emit(loadedState.copyWith(
            message: "Cập nhật thành công!",
          ));
          emit(loadedState.copyWith(
            listNoti: updatedNotiList,
            message: "",
          ));
        } else {
          emit(loadedState.copyWith(
              message: "Cập nhật thất bại, vui lòng thử lại!"));
          emit(loadedState.copyWith(message: ""));
        }
      }
    } catch (e) {
      print("Error at _handleUpdateNotiStatus: $e");
      emit(const NotiManagementState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }
}
