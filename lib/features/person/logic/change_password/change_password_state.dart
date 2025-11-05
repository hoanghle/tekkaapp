part of 'change_password_bloc.dart';

@freezed
class ChangePasswordState with _$ChangePasswordState {
  const factory ChangePasswordState.initial() = Initial;
  const factory ChangePasswordState.loading() = Loading;
  const factory ChangePasswordState.loaded({
    String? oldPasswordError,
    String? newPasswordError,
    String? confirmPasswordError,
    String? message,
  }) = Loaded;
  const factory ChangePasswordState.error(String message) = Error;

  const ChangePasswordState._();

  String? get oldPasswordError => mapOrNull(loaded: (loaded) => loaded.oldPasswordError);
  String? get newPasswordError => mapOrNull(loaded: (loaded) => loaded.newPasswordError);
  String? get confirmPasswordError => mapOrNull(loaded: (loaded) => loaded.confirmPasswordError);
  String? get message => mapOrNull(loaded: (loaded) => loaded.message);
  String get errorMessage => mapOrNull(error: (error) => error.message) ?? "";
}
