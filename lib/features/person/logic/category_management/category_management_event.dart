part of 'category_management_bloc.dart';

@freezed
class CategoryManagementEvent with _$CategoryManagementEvent {
  const factory CategoryManagementEvent.started() = _Started;
  const factory CategoryManagementEvent.activate(int id) = _Activate;
  const factory CategoryManagementEvent.unactivate(int id) = _Unactivate;
  const factory CategoryManagementEvent.delete(int id) = _Delete;
  const factory CategoryManagementEvent.rename({required int id, required String name}) = _Rename;
}