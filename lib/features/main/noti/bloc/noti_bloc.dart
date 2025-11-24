import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/models/noti/notification.dart';
import 'package:tekka_flutter_project/usecases/noti_usecase.dart';

part 'noti_event.dart';
part 'noti_state.dart';
part 'noti_bloc.freezed.dart';

class NotiBloc extends Bloc<NotiEvent, NotiState> {
  final NotiUsecases _notiUsecases = NotiUsecases();
  NotiBloc() : super(const NotiState.initial()) {
    on<_Started>(_handleStarted);
    on<_GetOrderNotis>(_handleGetOrderNotis);
    on<_ChangeTab>(_handleChangeTab);
    on<_ReadNoti>(_handleReadNoti);
    on<_ReadAllNoti>(_handleReadAllNoti);
  }

  FutureOr<void> _handleStarted(
    _Started event,
    Emitter<NotiState> emit,
  ) async {
    try {
      emit(const NotiState.loading());
      final List<Notification> orderNotis = await _notiUsecases.getOrderNotis();
      final List<Notification> systemNotis =
          await _notiUsecases.getSystemNotis();
      emit(NotiState.loaded(
          orderNotiList: orderNotis, systemNotiList: systemNotis));
    } catch (e) {
      print("Error at _handleStarted: $e");
      emit(const NotiState.error(
          errorMessage: "Đã có lỗi xảy ra, vui lòng thử lại"));
    }
  }

  FutureOr<void> _handleGetOrderNotis(
    _GetOrderNotis event,
    Emitter<NotiState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        final List<Notification> orderNotis =
            await _notiUsecases.getOrderNotis();
        emit(loadedState.copyWith(orderNotiList: orderNotis));
      }
    } catch (e) {
      print("Error at _handleGetOrderNotis: $e");
      emit(const NotiState.error(
          errorMessage: "Đã có lỗi xảy ra, vui lòng thử lại"));
    }
  }

  FutureOr<void> _handleChangeTab(
    _ChangeTab event,
    Emitter<NotiState> emit,
  ) async {
    if (state is Loaded) {
      final loadedState = state as Loaded;
      emit(loadedState.copyWith(selectedTabIndex: event.index));
    }
  }

  FutureOr<void> _handleReadNoti(
    _ReadNoti event,
    Emitter<NotiState> emit,
  ) async {
    try {} catch (e) {}
  }

  FutureOr<void> _handleReadAllNoti(
    _ReadAllNoti event,
    Emitter<NotiState> emit,
  ) async {
    try {} catch (e) {}
  }
}
