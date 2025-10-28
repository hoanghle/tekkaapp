part of 'category_bloc.dart';

@freezed
class CategoryState with _$CategoryState {
  const factory CategoryState.initial({
    String? name,
    int? selectedParentId,
    String? nameError,
    @Default([]) List<Category> categories,
    @Default([]) List<Category> parentCategories,
    @Default([]) List<Category> subCategories,
    @Default([]) List<Product> products,
    @Default([]) List<ProductVariantTemp> variantTemps,
    ProductTempInfo? tempProductInfo,
    @Default(0) int selectedAttributesCount,
  }) = Initial;

  const factory CategoryState.loading({
    String? message,
    ProductTempInfo? tempProductInfo,
  }) = Loading;

  const factory CategoryState.loadedCategories({
    required List<Category> categories,
    @Default([]) List<Category> parentCategories,
    @Default([]) List<Category> subCategories,
    int? selectedParentId,
    int? selectedChildId,
    @Default([]) List<Product> products,
    ProductTempInfo? tempProductInfo,
  }) = LoadedCategories;

  const factory CategoryState.loadedProducts({
    required List<Product> products,
    ProductTempInfo? tempProductInfo,
  }) = LoadedProducts;

  const factory CategoryState.productDetail({
    required Product product,
    @Default({}) Map<String, String> specs,
    ProductTempInfo? tempProductInfo,
  }) = ProductDetail;

  const factory CategoryState.success({
    required String message,
    ProductTempInfo? tempProductInfo,
  }) = Success;

  const factory CategoryState.createdCategory({
    required String message,
    required int categoryId,
  }) = CreatedCategory;

  const factory CategoryState.error({
    required String message,
    ProductTempInfo? tempProductInfo,
  }) = Error;

  const factory CategoryState.loadedAttributes(
      List<Attribute> attributes, {
        @Default([]) List<int> selectedAttributeIds,
        @Default('') String searchQuery,
        ProductTempInfo? tempProductInfo,
        @Default([]) List<Map<String, dynamic>> tempAttributes,

        // ✅ Thêm các field này để giữ dữ liệu category khi qua page 2
        @Default([]) List<Category> categories,
        @Default([]) List<Category> parentCategories,
        @Default([]) List<Category> subCategories,
        @Default([]) List<Product> products,
      }) = LoadedAttributes;


  const CategoryState._();

  String? get nameError => mapOrNull(initial: (v) => v.nameError);
  String? get name => mapOrNull(initial: (v) => v.name);
  int? get selectedParentId => mapOrNull(initial: (v) => v.selectedParentId);

  List<Category>? get categories => whenOrNull(
    initial: (name, selectedParentId, nameError, categories, parentCategories, subCategories, products, variantTemps, tempProductInfo, selectedAttributesCount) => categories,
    loadedCategories: (categories, parentCategories, subCategories, selectedParentId, selectedChildId, products, tempProductInfo ) => categories,
    loadedAttributes: (attributes, selectedAttributeIds, searchQuery, tempProductInfo, tempAttributes, categories, parentCategories, subCategories, products) => categories,
  );

  List<Category>? get parentCategories => whenOrNull(
    initial: (name, selectedParentId, nameError, categories, parentCategories, subCategories, products, variantTemps, tempProductInfo, selectedAttributesCount) => parentCategories,
    loadedCategories: (categories, parentCategories, subCategories, selectedParentId, selectedChildId, products, tempProductInfo) => parentCategories,
    loadedAttributes: (attributes, selectedAttributeIds, searchQuery, tempProductInfo, tempAttributes, categories, parentCategories, subCategories, products) => parentCategories,
  );

  List<Category>? get subCategories => whenOrNull(
    initial: (name, selectedParentId, nameError, categories, parentCategories, subCategories, products, variantTemps, tempProductInfo, selectedAttributesCount) => subCategories,
    loadedCategories: (categories, parentCategories, subCategories, selectedParentId, selectedChildId, products, tempProductInfo) => subCategories,
    loadedAttributes: (attributes, selectedAttributeIds, searchQuery, tempProductInfo, tempAttributes, categories, parentCategories, subCategories, products) => subCategories,
  );

  List<Product>? get products => whenOrNull(
    initial: (name, selectedParentId, nameError, categories, parentCategories, subCategories, products, variantTemps, tempProductInfo, selectedAttributesCount) => products,
    loadedProducts: (products, _) => products,
    loadedAttributes: (attributes, selectedAttributeIds, searchQuery, tempProductInfo, tempAttributes, categories, parentCategories, subCategories, products) => products,
  );

  List<ProductVariantTemp> get variantTemps => whenOrNull(
    initial: (name, selectedParentId, nameError, categories, parentCategories, subCategories, products, variantTemps, tempProductInfo, selectedAttributesCount) => variantTemps,
  ) ??
      [];

  ProductTempInfo? get tempProductInfo => whenOrNull(
    initial: (name, selectedParentId, nameError, categories, parentCategories, subCategories, products, variantTemps, tempProductInfo, selectedAttributesCount) => tempProductInfo,
    loadedCategories: (categories, parentCategories, subCategories, selectedParentId, selectedChildId, products, tempProductInfo) => tempProductInfo,
    loadedAttributes: (attributes, selectedAttributeIds, searchQuery, tempProductInfo, tempAttributes, categories, parentCategories, subCategories, products) => tempProductInfo,
    loadedProducts: (products, tempProductInfo) => tempProductInfo,
    productDetail: (product, specs, tempProductInfo) => tempProductInfo,
    success: (message, tempProductInfo) => tempProductInfo,
    error: (message, tempProductInfo) => tempProductInfo,
  );


}
