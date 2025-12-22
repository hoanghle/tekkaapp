import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/models/noti/notification.dart';
import 'package:tekka_flutter_project/models/noti/unread_noti_response.dart';
import 'package:tekka_flutter_project/models/order/order_model.dart';
import 'package:tekka_flutter_project/usecases/noti_usecase.dart';
import 'package:tekka_flutter_project/usecases/order_usecase.dart';

part 'noti_event.dart';
part 'noti_state.dart';
part 'noti_bloc.freezed.dart';

class NotiBloc extends Bloc<NotiEvent, NotiState> {
  final NotiUsecases _notiUsecases = NotiUsecases();
  final OrderUsecases _orderUsecases = OrderUsecases();

  NotiBloc() : super(const NotiState.initial()) {
    on<_Started>(_handleStarted);
    on<_GetOrderNotis>(_handleGetOrderNotis);
    on<_ChangeTab>(_handleChangeTab);
    on<_ReadNoti>(_handleReadNoti);
    on<_ReadAllNoti>(_handleReadAllNoti);
    on<_RefreshListNoti>(_handleRefreshListNoti);
    on<_GetOrder>(_handleGetOrder);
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
      final UnreadNotiResponse? unreadNotiResponse =
          await _notiUsecases.getUnreadNotis();
      if (unreadNotiResponse != null) {
        emit(
          NotiState.loaded(
            orderNotiList: orderNotis,
            systemNotiList: systemNotis,
            unreadOrderCount: unreadNotiResponse.orderUnreadCount,
            unreadSystemCount: unreadNotiResponse.systemUnreadCount,
            unreadTotalCount: unreadNotiResponse.totalUnreadCount,
          ),
        );
      } else {
        emit(
          NotiState.loaded(
            orderNotiList: orderNotis,
            systemNotiList: systemNotis,
          ),
        );
      }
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
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        final bool isUpdateSuccess =
            await _notiUsecases.readNotification(event.id);
        if (isUpdateSuccess) {
          if (loadedState.selectedTabIndex == 0) {
            final List<Notification> newOrderList =
                loadedState.orderNotiList.map((noti) {
              if (noti.id == event.id) {
                return noti.copyWith(isRead: true);
              }
              return noti;
            }).toList();
            emit(loadedState.copyWith(
              orderNotiList: newOrderList,
              unreadOrderCount: loadedState.unreadOrderCount - 1,
            ));

            // get order detail to navigate to detail page
            if (event.orderId != null) {
              final Order selectedOrder =
                  await _orderUsecases.getDetailedOrderById(event.orderId!);
              emit(loadedState.copyWith(selectedOrder: selectedOrder));
              emit(loadedState.copyWith(selectedOrder: null));
            }
          } else if (loadedState.selectedTabIndex == 1) {
            final List<Notification> newSystemList =
                loadedState.systemNotiList.map((noti) {
              if (noti.id == event.id) {
                return noti.copyWith(isRead: true);
              }
              return noti;
            }).toList();
            emit(loadedState.copyWith(
              systemNotiList: newSystemList,
              unreadSystemCount: loadedState.unreadSystemCount - 1,
            ));
          }
        }
      }
    } catch (e) {
      print("Error at _handleReadNoti: $e");
      emit(const NotiState.error(
          errorMessage: "Đã có lỗi xảy ra, vui lòng thử lại"));
    }
  }

  FutureOr<void> _handleReadAllNoti(
    _ReadAllNoti event,
    Emitter<NotiState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        final bool isUpdateSuccess = await _notiUsecases.readAllNotification(
          fromDate: event.fromDate,
          toDate: event.toDate,
          isGlobal: event.isGlobal,
        );
        if (isUpdateSuccess) {
          if (loadedState.selectedTabIndex == 0) {
            final List<Notification> newOrderList =
                await _notiUsecases.getOrderNotis();
            emit(loadedState.copyWith(
              orderNotiList: newOrderList,
              unreadOrderCount: 0,
            ));
          } else if (loadedState.selectedTabIndex == 1) {
            final List<Notification> newSystemList =
                await _notiUsecases.getSystemNotis();
            emit(loadedState.copyWith(
              systemNotiList: newSystemList,
              unreadSystemCount: 0,
            ));
          }
        } else {
          emit(loadedState.copyWith(
              message: "Đã có lỗi xảy ra, vui lòng thử lại"));
        }
      }
    } catch (e) {
      print("Error at _handleReadAllNoti: $e");
      emit(const NotiState.error(
          errorMessage: "Đã có lỗi xảy ra, vui lòng thử lại"));
    }
  }

  FutureOr<void> _handleRefreshListNoti(
    _RefreshListNoti event,
    Emitter<NotiState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        if (loadedState.selectedTabIndex == 0) {
          final List<Notification> newOrderList =
              await _notiUsecases.getOrderNotis();
          emit(loadedState.copyWith(orderNotiList: newOrderList));
        } else if (loadedState.selectedTabIndex == 1) {
          final List<Notification> newSystemList =
              await _notiUsecases.getSystemNotis();
          emit(loadedState.copyWith(systemNotiList: newSystemList));
        }
      }
    } catch (e) {
      print("Error at _handleRefreshListNoti: $e");
      emit(const NotiState.error(
          errorMessage: "Đã có lỗi xảy ra, vui lòng thử lại"));
    }
  }

  FutureOr<void> _handleGetOrder(
    _GetOrder event,
    Emitter<NotiState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        print(">>> _handleGetOrder: ${event.orderId}");
        final Order selectedOrder =
            await _orderUsecases.getDetailedOrderById(event.orderId);
        emit(loadedState.copyWith(selectedOrder: selectedOrder));
        emit(loadedState.copyWith(selectedOrder: null));
      }
    } catch (e) {
      print("Error at _handleGetOrder: $e");
      emit(const NotiState.error(
          errorMessage: "Đã có lỗi xảy ra, vui lòng thử lại"));
    }
  }
}
