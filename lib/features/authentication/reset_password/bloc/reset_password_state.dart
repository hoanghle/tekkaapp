part of 'reset_password_bloc.dart';

@freezed
class ResetPasswordState with _$ResetPasswordState {
  const factory ResetPasswordState.initial() = Initial;
  const factory ResetPasswordState.loading() = Loading;
  const factory ResetPasswordState.loaded({
    String? passwordError,
    String? confirmPasswordError,
  }) = Loaded;
  const factory ResetPasswordState.success() = Success;
  const factory ResetPasswordState.error(String message) = Error;

  const ResetPasswordState._();

  String? get passwordError => mapOrNull(loaded: (state) => state.passwordError);
  String? get confirmPasswordError => mapOrNull(loaded: (state) => state.confirmPasswordError);
}
