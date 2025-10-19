part of 'user_management_bloc.dart';

@freezed
class UserManagementEvent with _$UserManagementEvent {
  const factory UserManagementEvent.started(User currentUser) = _Started;
  const factory UserManagementEvent.getUsers() = _GetUsers;
  const factory UserManagementEvent.updateProfile({
    required int userId,
    String? userName,
    String? phoneNumber,
    int? gender,
  }) = _UpdateProfile;
  const factory UserManagementEvent.changeGender(int value) = _ChangeGender;
}