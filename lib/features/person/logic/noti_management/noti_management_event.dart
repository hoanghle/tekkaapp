part of 'noti_management_bloc.dart';

@freezed
class NotiManagementEvent with _$NotiManagementEvent {
  const factory NotiManagementEvent.started() = _Started;
  const factory NotiManagementEvent.loadSystemNotis({
    @Default(1) int page,
    @Default(10) int limit,
    @Default("") String fromDate,
    @Default("") String toDate,
    @Default("") String search,
  }) = _LoadSystemNotis;
  const factory NotiManagementEvent.loadMore() = _LoadMore;
  const factory NotiManagementEvent.createNoti({
    required String title,
    required String content,
    required bool isSendAllUser,
    @Default([]) List<int> recipientIds,
  }) = _CreateNoti;
  const factory NotiManagementEvent.updateNoti({
    required int notiId,
    String? title,
    String? content,
    List<int>? recipientIds,
  }) = _UpdateNoti;
  const factory NotiManagementEvent.deleteNoti(int notiId) = _DeleteNoti;
  const factory NotiManagementEvent.checkSendAllUser(bool isSendAll) = _CheckSendAllUser;
  const factory NotiManagementEvent.getAllUsers() = _GetAllUsers;
  const factory NotiManagementEvent.updateNewSelectedUserIdsList({
    required List<int> selectedUserIds,
  }) = _UpdateNewSelectedUserIdsList;
  const factory NotiManagementEvent.clearError() = _ClearError;
  const factory NotiManagementEvent.updateNotiStatus({
    required int notiId,
    required bool isActive,
  }) = _UpdateNotiStatus;
}