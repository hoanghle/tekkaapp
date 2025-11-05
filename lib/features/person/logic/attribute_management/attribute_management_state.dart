part of 'attribute_management_bloc.dart';

@freezed
class AttributeManagementState with _$AttributeManagementState {
  const factory AttributeManagementState.initial() = Initial;
  const factory AttributeManagementState.loading() = Loading;
  const factory AttributeManagementState.loaded({
    @Default([]) List<Attribute> attributes,
    @Default(false) bool isLoading,
    String? message,
  }) = Loaded;
  const factory AttributeManagementState.error(String errorMessage) = Error;

  const AttributeManagementState._();

  List<Attribute> get attributeList => mapOrNull(loaded: (loaded) => loaded.attributes) ?? [];
  String? get message => mapOrNull(loaded: (loaded) => loaded.message);
  bool get isLoading => mapOrNull(loaded: (loaded) => loaded.isLoading) ?? false;
  String? get errorMessage => mapOrNull(error: (error) => error.errorMessage);
}
