part of 'reset_password_bloc.dart';

@freezed
class ResetPasswordEvent with _$ResetPasswordEvent {
  const factory ResetPasswordEvent.resetPassword({
    required String email,
    required String newPassword,
    required String confirmedPassword,
  }) = _ResetPassword;
}