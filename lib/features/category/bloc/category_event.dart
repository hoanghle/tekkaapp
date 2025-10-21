part of 'category_bloc.dart';

@freezed
class CategoryEvent with _$CategoryEvent {
  const factory CategoryEvent.started() = _Started;
  const factory CategoryEvent.getAllCategories() = _GetAllCategories;
  const factory CategoryEvent.getAllAttributes() = _GetAllAttributes;
  const factory CategoryEvent.searchAttributes(String query) = _SearchAttributes;
  const factory CategoryEvent.attributeToggled(int attributeId) = _AttributeToggled;
  const factory CategoryEvent.nameChanged(String name) = _NameChanged;
  const factory CategoryEvent.parentChanged(int? parentId) = _ParentChanged;
  const factory CategoryEvent.createCategory({
    required String name,
    String? imageUrl,
    int? parentId,
  }) = _CreateCategory;
  const factory CategoryEvent.deleteCategory(int id) = _DeleteCategory;
  const factory CategoryEvent.updateCategory({
    required int id,
    required String name,
    String? imageUrl,
    int? parentId,
  }) = _UpdateCategory;
  const factory CategoryEvent.addAttributeToCategory({
    required int categoryId,
    required int attributeId,
  }) = _AddAttributeToCategory;
}
