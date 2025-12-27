part of 'user_management_bloc.dart';

@freezed
class UserManagementEvent with _$UserManagementEvent {
  const factory UserManagementEvent.started(User currentUser) = _Started;
  const factory UserManagementEvent.getUsers({String? query}) = _GetUsers;
  const factory UserManagementEvent.updateProfile({
    required int userId,
    String? userName,
    String? phoneNumber,
    int? gender,
  }) = _UpdateProfile;
  const factory UserManagementEvent.changeGender(int value) = _ChangeGender;
  const factory UserManagementEvent.activateUser(int id) = _ActivateUser;
  const factory UserManagementEvent.unactivateUser(int id) = _UnactivateUser;
  const factory UserManagementEvent.chooseRole(int roleId) = _ChooseRole;
  const factory UserManagementEvent.changeRole(int id, int roleId) = _ChangeRole;
}