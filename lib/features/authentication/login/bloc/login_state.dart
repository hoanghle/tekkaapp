part of 'login_bloc.dart';

@freezed
class LoginState with _$LoginState {
  const factory LoginState.initial() = Initial;
  const factory LoginState.loading() = Loading;
  const factory LoginState.loaded({
    String? emailError,
    String? passwordError,
    String? errorMessage,
  }) = Loaded;
  const factory LoginState.success() = Success;
  const factory LoginState.error(String message) = Error;
  const factory LoginState.notVerified() = NotVerified;

  const LoginState._();

  String? get emailError => mapOrNull(loaded: (state) => state.emailError);
  String? get passwordError => mapOrNull(loaded: (state) => state.passwordError);
  String? get errorMessage => mapOrNull(loaded: (state) => state.errorMessage);
}
