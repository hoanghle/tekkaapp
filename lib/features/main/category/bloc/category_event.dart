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

  //product
  const factory CategoryEvent.createProduct({
    required String name,
    required int price,
    required int amount,
    required int discount,
    required String description,
    required int categoryId,
    required String image,
    @Default([]) List<Map<String, dynamic>> attributes,
  }) = _CreateProduct;
  const factory CategoryEvent.saveSelectedAttributes(
      List<Map<String, dynamic>> attributes,
      ) = _SaveSelectedAttributes;
  const factory CategoryEvent.saveTempInfo({
    required String name,
    required int price,
    required int amount,
    required int discount,
    required String description,
    required int categoryId,
    required String image,
  }) = _SaveTempInfo;
  const factory CategoryEvent.saveTempVariants({
    required List<Variant> variants,
  }) = _SaveTempVariants;
  //variant
  const factory CategoryEvent.addVariantTemp(ProductVariantTemp variant) =
      _AddVariantTemp;
  const factory CategoryEvent.removeVariantTemp(int index) = _RemoveVariantTemp;
  const factory CategoryEvent.createVariant({
    required int productId,
    required String sku,
    required int price,
    required int amount,
    required List<Map<String, dynamic>> options,
  }) = _CreateVariant;
  const factory CategoryEvent.generateVariantsAuto({
    required int attr1Id,
    int? attr2Id,
    required List<String> attr1Values,
    required List<String> attr2Values,
    required ProductTempInfo tempInfo,
    required String skuPrefix,
  }) = _GenerateVariantsAuto;
  const factory CategoryEvent.createFullProductWithVariants({
    required ProductTempInfo tempInfo,
    required List<Map<String, dynamic>> attributes,
    required List<ProductVariantTemp> variants,
  }) = _CreateFullProductWithVariants;
  const factory CategoryEvent.submitFullProduct() = _SubmitFullProduct;
  const factory CategoryEvent.completeAddAttributes({
    required ProductTempInfo tempInfo,
    required Map<int, TextEditingController> controllers,
  }) = _CompleteAddAttributes;
  const factory CategoryEvent.addAttributesToProduct({
    required int productId,
    required List<Map<String, dynamic>> attributes,
  }) = _AddAttributesToProduct;
  const factory CategoryEvent.createFullProduct({
    required ProductTempInfo tempInfo,
    required List<Map<String, dynamic>> attributes,
  }) = _CreateFullProduct;
  const factory CategoryEvent.updateProduct({
    required int id,
    required String name,
    required int price,
    required int amount,
    required int discount,
    required String description,
    required int categoryId,
    required String image,
  }) = _UpdateProduct;
  const factory CategoryEvent.updateProductAttributes({
    required int productId,
    required List<Map<String, dynamic>> attributes,
  }) = _UpdateProductAttributes;
  const factory CategoryEvent.updateVariantsBulk({
    required int productId,
    required List<Map<String, dynamic>> variants,
  }) = _UpdateVariantsBulk;
  const factory CategoryEvent.deleteProduct(int id) = _DeleteProduct;
  const factory CategoryEvent.getAllProducts() = _GetAllProducts;
  const factory CategoryEvent.getProductById(int id) = _GetProductById;
  const factory CategoryEvent.searchProducts({
    required String query,
    required int categoryId,
  }) = _SearchProducts;
  const factory CategoryEvent.getProductsByCategory(int categoryId) =
      _GetProductsByCategory;
  const factory CategoryEvent.uploadImage(File image) = _UploadImage;
  const factory CategoryEvent.pickImage() = _PickImage;
  //cập nhật isActive
  const factory CategoryEvent.toggleProductStatus({
    required int id,
    required bool isActive,
  }) = _ToggleProductStatus;
  const factory CategoryEvent.activateProduct(int id) = _ActivateProduct;
  const factory CategoryEvent.deactivateProduct(int id) = _DeactivateProduct;
}
