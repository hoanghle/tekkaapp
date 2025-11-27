import 'dart:async';
import 'dart:isolate';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/models/noti/notification.dart';
import 'package:tekka_flutter_project/usecases/noti_usecase.dart';

part 'noti_management_event.dart';
part 'noti_management_state.dart';
part 'noti_management_bloc.freezed.dart';

class NotiManagementBloc
    extends Bloc<NotiManagementEvent, NotiManagementState> {
  final NotiUsecases _notiUsecases = NotiUsecases();
  NotiManagementBloc() : super(const NotiManagementState.initial()) {
    on<_Started>(_handleStarted);
    on<_LoadSystemNotis>(_handleLoadSystemNotis);
    on<_CheckSendAllUser>(_handleCheckSendAllUser);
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
            await _notiUsecases.getAdminSystemNotis();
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
}
