part of 'noti_management_bloc.dart';

@freezed
class NotiManagementState with _$NotiManagementState {
  const factory NotiManagementState.initial() = Initial;
  const factory NotiManagementState.loading() = Loading;
  const factory NotiManagementState.loaded({
    @Default([]) List<Notification> listNoti,
    @Default(true) bool isSendAllUser,
    @Default([]) List<int> selectedUserIds,
    @Default(false) bool isLoading
  }) = Loaded;
  const factory NotiManagementState.error(String errorMessage) = Error;

  const NotiManagementState._();

  List<Notification> get notiList => mapOrNull(loaded: (state) => state.listNoti) ?? [];
  bool get isLoading => mapOrNull(loaded: (state) => state.isLoading) ?? false;
  bool get isSendAllUser => mapOrNull(loaded: (state) => state.isSendAllUser) ?? true;
  List<int> get selectedUserIds => mapOrNull(loaded: (state) => state.selectedUserIds) ?? [];
  String get errorMessage => mapOrNull(error: (state) => state.errorMessage) ?? "";
}
