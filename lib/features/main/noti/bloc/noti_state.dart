part of 'noti_bloc.dart';

@freezed
class NotiState with _$NotiState {
  const factory NotiState.initial() = Initial;
  const factory NotiState.loading() = Loading;
  const factory NotiState.loaded({
    @Default([]) List<Notification> orderNotiList,
    @Default([]) List<Notification> systemNotiList,
    @Default(0) int selectedTabIndex,
    @Default('') String unreadNotiCount,
    String? message
  }) = Loaded;
  const factory NotiState.error({String? errorMessage}) = Error;

  const NotiState._();

  List<Notification> get orderNotiList => mapOrNull(loaded: (state) => state.orderNotiList) ?? [];
  List<Notification> get systemNotiList => mapOrNull(loaded: (state) => state.systemNotiList) ?? [];
  int get selectedTabIndex => mapOrNull(loaded: (state) => state.selectedTabIndex) ?? 0;
  String get unreadNotiCount => mapOrNull(loaded: (state) => state.unreadNotiCount) ?? '';
  String? get message => mapOrNull(loaded: (state) => state.message);
  String? get errorMessage => mapOrNull(error: (state) => state.errorMessage);
}
