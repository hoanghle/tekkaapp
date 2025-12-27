part of 'product_bloc.dart';

@freezed
class ProductEvent with _$ProductEvent {
  const factory ProductEvent.createProduct({
    required String name,
    required int price,
    required int amount,
    required int discount,
    required String description,
    required int categoryId,
    required String image,
    @Default([]) List<Map<String, dynamic>> attributes,
  }) = _CreateProduct;
  const factory ProductEvent.attributeToggled(int attributeId) =
  _AttributeToggled;
  const factory ProductEvent.confirmDeselectAttribute(int attributeId) =
  _ConfirmDeselectAttribute;
  const factory ProductEvent.parentChanged(int? parentId) = _ParentChanged;
  const factory ProductEvent.getAttributesByCategory(int categoryId) =
  _GetAttributesByCategory;
  const factory ProductEvent.getAllCategories() = _GetAllCategories;
  const factory ProductEvent.getAllCategoriesAndProducts() =
  _GetAllCategoriesAndProducts;
  const factory ProductEvent.saveSelectedAttributes(
      List<Map<String, dynamic>> attributes,
      ) = _SaveSelectedAttributes;
  const factory ProductEvent.saveTempInfo({
    required String name,
    required int price,
    required int amount,
    required int discount,
    required String description,
    required int categoryId,
    required String image,
  }) = _SaveTempInfo;
  const factory ProductEvent.saveTempVariants({
    required List<Variant> variants,
  }) = _SaveTempVariants;
  //variant
  const factory ProductEvent.addVariantTemp(ProductVariantTemp variant) =
  _AddVariantTemp;
  const factory ProductEvent.removeVariantTemp(int index) = _RemoveVariantTemp;
  const factory ProductEvent.createVariant({
    required int productId,
    required String sku,
    required int price,
    required int amount,
    required List<Map<String, dynamic>> options,
  }) = _CreateVariant;
  const factory ProductEvent.generateVariantsAuto({
    required int attr1Id,
    int? attr2Id,
    required List<String> attr1Values,
    required List<String> attr2Values,
    required ProductTempInfo tempInfo,
    required String skuPrefix,
  }) = _GenerateVariantsAuto;
  const factory ProductEvent.createFullProductWithVariants({
    required ProductTempInfo tempInfo,
    required List<Map<String, dynamic>> attributes,
    required List<ProductVariantTemp> variants,
  }) = _CreateFullProductWithVariants;
  const factory ProductEvent.submitFullProduct() = _SubmitFullProduct;
  const factory ProductEvent.completeAddAttributes({
    required ProductTempInfo tempInfo,
    required Map<int, TextEditingController> controllers,
  }) = _CompleteAddAttributes;
  const factory ProductEvent.addAttributesToProduct({
    required int productId,
    required List<Map<String, dynamic>> attributes,
  }) = _AddAttributesToProduct;
  const factory ProductEvent.createFullProduct({
    required ProductTempInfo tempInfo,
    required List<Map<String, dynamic>> attributes,
  }) = _CreateFullProduct;
  const factory ProductEvent.updateProduct({
    required int id,
    required String name,
    required int price,
    required int amount,
    required int discount,
    required String description,
    required int categoryId,
    required String image,
  }) = _UpdateProduct;
  const factory ProductEvent.updateProductAttributes({
    required int productId,
    required List<Map<String, dynamic>> attributes,
  }) = _UpdateProductAttributes;
  const factory ProductEvent.updateVariantsBulk({
    required int productId,
    required List<Map<String, dynamic>> variants,
  }) = _UpdateVariantsBulk;
  const factory ProductEvent.deleteProduct(int id) = _DeleteProduct;
  const factory ProductEvent.getAllProducts() = _GetAllProducts;
  const factory ProductEvent.getAllProductsWithFilter({
    int? categoryId,
    String? priceSort,
    String? ratingSort,
    required bool isNewest,
    double? minPrice,
    double? maxPrice,
  }) = _GetAllProductsWithFilter;
  const factory ProductEvent.loadMoreProducts() = _LoadMoreProducts;
  const factory ProductEvent.getProductById(int id) = _GetProductById;
  const factory ProductEvent.searchProducts({
    required String query,
    required int categoryId,
  }) = _SearchProducts;
  const factory ProductEvent.getProductsByCategory(int categoryId) =
  _GetProductsByCategory;
  const factory ProductEvent.uploadImage(File image) = _UploadImage;
  const factory ProductEvent.pickImage() = _PickImage;
  //isActive
  const factory ProductEvent.toggleProductStatus({
    required int id,
    required bool isActive,
  }) = _ToggleProductStatus;
  const factory ProductEvent.activateProduct(int id) = _ActivateProduct;
  const factory ProductEvent.deactivateProduct(int id) = _DeactivateProduct;
  const factory ProductEvent.getAllProductsByAdmin({
    required int page,
    required int limit,
    required int isActive,
    String? search,
  }) = _GetAllProductsByAdmin;
}
