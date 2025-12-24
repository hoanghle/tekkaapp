part of 'attribute_management_bloc.dart';

@freezed
class AttributeManagementEvent with _$AttributeManagementEvent {
  const factory AttributeManagementEvent.started() = _Started;
  const factory AttributeManagementEvent.addAttribute(String name) =
      _AddAttribute;
  const factory AttributeManagementEvent.updateAttribute(
    {required int id,
    String? name,
    int? isActive}
  ) = _UpdateAttribute;
  const factory AttributeManagementEvent.search(String query) = _Search;
}
