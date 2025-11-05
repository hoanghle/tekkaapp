part of 'user_management_bloc.dart';

@freezed
class UserManagementState with _$UserManagementState {
  const factory UserManagementState.initial() = Initial;
  const factory UserManagementState.loading() = Loading;
  const factory UserManagementState.loaded({
    @Default([]) List<User> users,
    @Default(1) int selectedGender,
    String? userNameError,
    String? phoneNumberError,
    String? message,
    int? selectedRoleId,
    @Default(false) bool isLoading,
  }) = Loaded;
  const factory UserManagementState.error(String message) = Error;

  const UserManagementState._();

  List<User> get users => mapOrNull(loaded: (state) => state.users) ?? [];
  String? get message => mapOrNull(loaded: (state) => state.message);
  String? get userNameError => mapOrNull(loaded: (state) => state.userNameError);
  String? get phoneNumberError => mapOrNull(loaded: (state) => state.phoneNumberError);
  int get selectedGender => mapOrNull(loaded: (state) => state.selectedGender) ?? 1;
  int? get selectedRoleId => mapOrNull(loaded: (state) => state.selectedRoleId);
  bool get isLoading => mapOrNull(loaded: (state) => state.isLoading) ?? false;
  String get errorMessage => mapOrNull(error: (state) => state.message) ?? "";
}
