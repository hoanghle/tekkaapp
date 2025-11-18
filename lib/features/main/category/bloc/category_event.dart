part of 'category_bloc.dart';

@freezed
class CategoryEvent with _$CategoryEvent {
  const factory CategoryEvent.started() = _Started;
  const factory CategoryEvent.getAllCategoriesAndProducts() =
      _GetAllCategoriesAndProducts;
  const factory CategoryEvent.getAllCategories() = _GetAllCategories;
  const factory CategoryEvent.getAllAttributes() = _GetAllAttributes;
  const factory CategoryEvent.getAttributesByCategory(int categoryId) =
      _GetAttributesByCategory;
  const factory CategoryEvent.searchAttributes(String query) =
      _SearchAttributes;
  const factory CategoryEvent.attributeToggled(int attributeId) =
      _AttributeToggled;
  const factory CategoryEvent.variantAttr1Changed(int? attrId) = _VariantAttr1Changed;
  const factory CategoryEvent.variantAttr2Changed(int? attrId) = _VariantAttr2Changed;
  const factory CategoryEvent.nameChanged(String name) = _NameChanged;
  const factory CategoryEvent.parentChanged(int? parentId) = _ParentChanged;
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
  const factory CategoryEvent.saveTempCategoryInfo({
    required String name,
    int? parentId,
  }) = _SaveTempCategoryInfo;
  const factory CategoryEvent.createFullCategory({
    required String name,
    String? imageUrl,
    int? parentId,
    required List<int> attributeIds,
  }) = _CreateFullCategory;
}
