part of 'noti_management_bloc.dart';

@freezed
class NotiManagementState with _$NotiManagementState {
  const factory NotiManagementState.initial() = Initial;
  const factory NotiManagementState.loading() = Loading;
  const factory NotiManagementState.loaded({
    @Default([]) List<Notification> listNoti,
    @Default(true) bool isSendAllUser,
    @Default([]) List<int> selectedUserIds,
    @Default([]) List<User> allUsers,
    @Default(false) bool isLoading,
    String? titleError,
    String? contentError,
    String? recipientError,
    @Default(false) bool isSuccess,
    String? message,
  }) = Loaded;
  const factory NotiManagementState.error(String errorMessage) = Error;

  const NotiManagementState._();

  List<Notification> get notiList => mapOrNull(loaded: (state) => state.listNoti) ?? [];
  bool get isLoading => mapOrNull(loaded: (state) => state.isLoading) ?? false;
  bool get isSendAllUser => mapOrNull(loaded: (state) => state.isSendAllUser) ?? true;
  List<User> get allUsers => mapOrNull(loaded: (state) => state.allUsers) ?? [];
  List<int> get selectedUserIds => mapOrNull(loaded: (state) => state.selectedUserIds) ?? [];
  String? get titleError => mapOrNull(loaded: (state) => state.titleError);
  String? get contentError => mapOrNull(loaded: (state) => state.contentError);
  String? get recipientError => mapOrNull(loaded: (state) => state.recipientError);
  bool get isSuccess => mapOrNull(loaded: (state) => state.isSuccess) ?? false;
  String? get message => mapOrNull(loaded: (state) => state.message);
  String get errorMessage => mapOrNull(error: (state) => state.errorMessage) ?? "";
}
