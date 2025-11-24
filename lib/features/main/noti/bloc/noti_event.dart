part of 'noti_bloc.dart';

@freezed
class NotiEvent with _$NotiEvent {
  const factory NotiEvent.started() = _Started;
  const factory NotiEvent.getSystemNotis() = _GetSystemNotis;
  const factory NotiEvent.getOrderNotis() = _GetOrderNotis;
  const factory NotiEvent.readNoti(int id) = _ReadNoti;
  const factory NotiEvent.readAllNoti() = _ReadAllNoti;
  const factory NotiEvent.changeTab(int index) = _ChangeTab;
}