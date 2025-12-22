part of 'noti_bloc.dart';

@freezed
class NotiEvent with _$NotiEvent {
  const factory NotiEvent.started() = _Started;
  const factory NotiEvent.getSystemNotis() = _GetSystemNotis;
  const factory NotiEvent.getOrderNotis() = _GetOrderNotis;
  const factory NotiEvent.readNoti(int id, {int? orderId}) = _ReadNoti;
  
  const factory NotiEvent.readAllNoti({
    required String fromDate,
    required String toDate,
    required bool isGlobal,
  }) = _ReadAllNoti;
  const factory NotiEvent.changeTab(int index) = _ChangeTab;
  const factory NotiEvent.refreshListNoti(int tabIndex) = _RefreshListNoti;
  const factory NotiEvent.getOrder(int orderId) = _GetOrder;
}