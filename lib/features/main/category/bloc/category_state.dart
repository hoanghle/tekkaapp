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
    @Default([]) List<Category> categories,
    @Default([]) List<Category> parentCategories,
    @Default([]) List<Category> subCategories,
    int? selectedParentId,
    int? selectedChildId,
  }) = LoadedProducts;

  const factory CategoryState.productDetail({
    required Product product,
    @Default({}) Map<String, String> specs,
    ProductTempInfo? tempProductInfo,
    @Default([]) List<Product> relatedProducts,
  }) = ProductDetail;

  const factory CategoryState.success({
    required String message,
    ProductTempInfo? tempProductInfo,
    @Default([]) List<Product> products,
  }) = Success;

  const factory CategoryState.createdCategory({
    required String message,
    required int categoryId,
    int? parentId,
  }) = CreatedCategory;

  const factory CategoryState.error({
    required String message,
    ProductTempInfo? tempProductInfo,
  }) = Error;

  const factory CategoryState.validationError({
    String? nameError,
    String? priceError,
    String? amountError,
    String? categoryError,
    String? imageError,
    ProductTempInfo? tempProductInfo,
    @Default([]) List<Category> categories,
    @Default([]) List<Category> parentCategories,
    @Default([]) List<Category> subCategories,
  }) = ValidationError;

  const factory CategoryState.loadedAttributes(
      List<Attribute> attributes, {
        @Default([]) List<int> selectedAttributeIds,
        @Default('') String searchQuery,
        ProductTempInfo? tempProductInfo,
        @Default([]) List<Map<String, dynamic>> tempAttributes,

        //giữ dữ liệu category khi qua page 2
        @Default([]) List<Category> categories,
        @Default([]) List<Category> parentCategories,
        @Default([]) List<Category> subCategories,
        @Default([]) List<Product> products,
        
        //attr để tạo variant
        int? selectedAttr1,
        int? selectedAttr2,
      }) = LoadedAttributes;

  const CategoryState._();

  String? get nameError => mapOrNull(
    initial: (v) => v.nameError,
    validationError: (v) => v.nameError,
  );
  String? get priceError => mapOrNull(validationError: (v) => v.priceError);
  String? get amountError => mapOrNull(validationError: (v) => v.amountError);
  String? get categoryError => mapOrNull(validationError: (v) => v.categoryError);
  String? get imageError => mapOrNull(validationError: (v) => v.imageError);
  
  String? get name => mapOrNull(initial: (v) => v.name);
  
  int? get selectedParentId => whenOrNull(
    initial: (name, selectedParentId, nameError, categories, parentCategories, subCategories, products, variantTemps, tempProductInfo, selectedAttributesCount) => selectedParentId,
    loadedCategories: (categories, parentCategories, subCategories, selectedParentId, selectedChildId, products, tempProductInfo) => selectedParentId,
    loadedProducts: (products, tempProductInfo, categories, parentCategories, subCategories, selectedParentId, selectedChildId) => selectedParentId,
  );
  
  int? get selectedChildId => whenOrNull(
    loadedCategories: (categories, parentCategories, subCategories, selectedParentId, selectedChildId, products, tempProductInfo) => selectedChildId,
    loadedProducts: (products, tempProductInfo, categories, parentCategories, subCategories, selectedParentId, selectedChildId) => selectedChildId,
  );

  List<Category>? get categories => whenOrNull(
    initial: (name, selectedParentId, nameError, categories, parentCategories, subCategories, products, variantTemps, tempProductInfo, selectedAttributesCount) => categories,
    loadedCategories: (categories, parentCategories, subCategories, selectedParentId, selectedChildId, products, tempProductInfo ) => categories,
    loadedProducts: (products, tempProductInfo, categories, parentCategories, subCategories, selectedParentId, selectedChildId) => categories,
    loadedAttributes: (attributes, selectedAttributeIds, searchQuery, tempProductInfo, tempAttributes, categories, parentCategories, subCategories, products, selectedAttr1, selectedAttr2) => categories,
    validationError: (nameError, priceError, amountError, categoryError, imageError, tempProductInfo, categories, parentCategories, subCategories) => categories,
  );

  List<Category>? get parentCategories => whenOrNull(
    initial: (name, selectedParentId, nameError, categories, parentCategories, subCategories, products, variantTemps, tempProductInfo, selectedAttributesCount) => parentCategories,
    loadedCategories: (categories, parentCategories, subCategories, selectedParentId, selectedChildId, products, tempProductInfo) => parentCategories,
    loadedProducts: (products, tempProductInfo, categories, parentCategories, subCategories, selectedParentId, selectedChildId) => parentCategories,
    loadedAttributes: (attributes, selectedAttributeIds, searchQuery, tempProductInfo, tempAttributes, categories, parentCategories, subCategories, products, selectedAttr1, selectedAttr2) => parentCategories,
    validationError: (nameError, priceError, amountError, categoryError, imageError, tempProductInfo, categories, parentCategories, subCategories) => parentCategories,
  );

  List<Category>? get subCategories => whenOrNull(
    initial: (name, selectedParentId, nameError, categories, parentCategories, subCategories, products, variantTemps, tempProductInfo, selectedAttributesCount) => subCategories,
    loadedCategories: (categories, parentCategories, subCategories, selectedParentId, selectedChildId, products, tempProductInfo) => subCategories,
    loadedProducts: (products, tempProductInfo, categories, parentCategories, subCategories, selectedParentId, selectedChildId) => subCategories,
    loadedAttributes: (attributes, selectedAttributeIds, searchQuery, tempProductInfo, tempAttributes, categories, parentCategories, subCategories, products, selectedAttr1, selectedAttr2) => subCategories,
    validationError: (nameError, priceError, amountError, categoryError, imageError, tempProductInfo, categories, parentCategories, subCategories) => subCategories,
  );

  List<Product>? get products => whenOrNull(
    initial: (name, selectedParentId, nameError, categories, parentCategories, subCategories, products, variantTemps, tempProductInfo, selectedAttributesCount) => products,
    loadedProducts: (products, tempProductInfo, categories, parentCategories, subCategories, selectedParentId, selectedChildId) => products,
    loadedAttributes: (attributes, selectedAttributeIds, searchQuery, tempProductInfo, tempAttributes, categories, parentCategories, subCategories, products, selectedAttr1, selectedAttr2) => products,
    success: (message, tempProductInfo, products) => products,
    loadedCategories: (categories, parentCategories, subCategories, selectedParentId, selectedChildId, products, tempProductInfo) => products,
  );

  List<ProductVariantTemp> get variantTemps => whenOrNull(
    initial: (name, selectedParentId, nameError, categories, parentCategories, subCategories, products, variantTemps, tempProductInfo, selectedAttributesCount) => variantTemps,
  ) ??
      [];

  ProductTempInfo? get tempProductInfo => whenOrNull(
    initial: (name, selectedParentId, nameError, categories, parentCategories, subCategories, products, variantTemps, tempProductInfo, selectedAttributesCount) => tempProductInfo,
    loadedCategories: (categories, parentCategories, subCategories, selectedParentId, selectedChildId, products, tempProductInfo) => tempProductInfo,
    loadedAttributes: (attributes, selectedAttributeIds, searchQuery, tempProductInfo, tempAttributes, categories, parentCategories, subCategories, products, selectedAttr1, selectedAttr2) => tempProductInfo,
    loadedProducts: (products, tempProductInfo, categories, parentCategories, subCategories, selectedParentId, selectedChildId) => tempProductInfo,
    productDetail: (product, specs, tempProductInfo, relatedProducts) => tempProductInfo,
    success: (message, tempProductInfo, products) => tempProductInfo,
    error: (message, tempProductInfo) => tempProductInfo,
  );
}
