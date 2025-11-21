part of 'product_bloc.dart';

@freezed
class ProductState with _$ProductState {
  const factory ProductState.initial({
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

  const factory ProductState.loading({
    String? message,
    ProductTempInfo? tempProductInfo,
  }) = Loading;

  const factory ProductState.loadedCategories({
    required List<Category> categories,
    @Default([]) List<Category> parentCategories,
    @Default([]) List<Category> subCategories,
    int? selectedParentId,
    int? selectedChildId,
    int? currentCategoryId,
    @Default([]) List<Product> products,
    ProductTempInfo? tempProductInfo,
    @Default(1) int currentPage,
    @Default(true) bool hasMore,
    @Default(false) bool isLoadingMore,
    String? currentPriceSort,
    String? currentRatingSort,
    bool? currentIsNewest,
    double? currentMinPrice,
    double? currentMaxPrice,
  }) = LoadedCategories;

  const factory ProductState.loadedProducts({
    required List<Product> products,
    ProductTempInfo? tempProductInfo,
    @Default([]) List<Category> categories,
    @Default([]) List<Category> parentCategories,
    @Default([]) List<Category> subCategories,
    int? selectedParentId,
    int? selectedChildId,
  }) = LoadedProducts;

  const factory ProductState.productDetail({
    required Product product,
    @Default({}) Map<String, String> specs,
    ProductTempInfo? tempProductInfo,
    @Default([]) List<Product> relatedProducts,
  }) = ProductDetail;

  const factory ProductState.success({
    required String message,
    ProductTempInfo? tempProductInfo,
    @Default([]) List<Product> products,
  }) = Success;

  const factory ProductState.createdCategory({
    required String message,
    required int categoryId,
    int? parentId,
  }) = CreatedCategory;

  const factory ProductState.error({
    required String message,
    ProductTempInfo? tempProductInfo,
  }) = Error;

  const factory ProductState.validationError({
    String? nameError,
    String? priceError,
    String? amountError,
    String? categoryError,
    String? imageError,
    String? discountError,
    ProductTempInfo? tempProductInfo,
    @Default([]) List<Category> categories,
    @Default([]) List<Category> parentCategories,
    @Default([]) List<Category> subCategories,
  }) = ValidationError;

  const factory ProductState.loadedAttributes(
      List<Attribute> attributes, {
        @Default([]) List<int> selectedAttributeIds,
        @Default('') String searchQuery,
        ProductTempInfo? tempProductInfo,
        @Default([]) List<Map<String, dynamic>> tempAttributes,

        @Default([]) List<Category> categories,
        @Default([]) List<Category> parentCategories,
        @Default([]) List<Category> subCategories,
        @Default([]) List<Product> products,

        int? selectedAttr1,
        int? selectedAttr2,
      }) = LoadedAttributes;

  const factory ProductState.confirmAttributeDeselect({
    required int attributeId,
    required String attributeName,
    required int variantsCount,
    required List<Attribute> attributes,
    required List<int> selectedAttributeIds,
    ProductTempInfo? tempProductInfo,
    @Default([]) List<Map<String, dynamic>> tempAttributes,
    @Default([]) List<Category> categories,
    @Default([]) List<Category> parentCategories,
    @Default([]) List<Category> subCategories,
    @Default([]) List<Product> products,
  }) = ConfirmAttributeDeselect;

  const ProductState._();

  String? get nameError => mapOrNull(
    initial: (v) => v.nameError,
    validationError: (v) => v.nameError,
  );
  String? get priceError => mapOrNull(validationError: (v) => v.priceError);
  String? get amountError => mapOrNull(validationError: (v) => v.amountError);
  String? get categoryError =>
      mapOrNull(validationError: (v) => v.categoryError);
  String? get imageError => mapOrNull(validationError: (v) => v.imageError);
  String? get discountError => mapOrNull(
    validationError: (ValidationError v) => v.discountError,
  );
  String? get name => mapOrNull(initial: (v) => v.name);

  int? get selectedParentId => mapOrNull(
    initial: (state) => state.selectedParentId,
    loadedCategories: (state) => state.selectedParentId,
    loadedProducts: (state) => state.selectedParentId,
  );

  int? get selectedChildId => mapOrNull(
      loadedCategories: (state) => state.selectedChildId,
      loadedProducts: (state) => state.selectedChildId);

  List<Category>? get categories => mapOrNull(
    initial: (state) => state.categories,
    loadedCategories: (state) => state.categories,
    loadedProducts: (state) => state.categories,
    loadedAttributes: (state) => state.categories,
    validationError: (state) => state.categories,
  );

  List<Category>? get parentCategories => mapOrNull(
    initial: (state) => state.parentCategories,
    loadedCategories: (state) => state.parentCategories,
    loadedProducts: (state) => state.parentCategories,
    loadedAttributes: (state) => state.parentCategories,
    validationError: (state) => state.parentCategories,
  );

  List<Category>? get subCategories => mapOrNull(
    initial: (state) => state.subCategories,
    loadedCategories: (state) => state.subCategories,
    loadedProducts: (state) => state.subCategories,
    loadedAttributes: (state) => state.subCategories,
    validationError: (state) => state.subCategories,
  );

  List<Product>? get products => mapOrNull(
    initial: (state) => state.products,
    loadedProducts: (state) => state.products,
    loadedAttributes: (state) => state.products,
    success: (state) => state.products,
    loadedCategories: (state) => state.products,
  );

  int get currentPage => mapOrNull(
    loadedCategories: (state) => state.currentPage,
  ) ?? 1;

  bool get hasMore => mapOrNull(
    loadedCategories: (state) => state.hasMore,
  ) ?? true;

  bool get isLoadingMore => mapOrNull(
    loadedCategories: (state) => state.isLoadingMore,
  ) ?? false;

  List<ProductVariantTemp> get variantTemps =>
      mapOrNull(
        initial: (state) => state.variantTemps,
      ) ?? [];

  ProductTempInfo? get tempProductInfo => mapOrNull(
    initial: (state) => state.tempProductInfo,
    loadedCategories: (state) => state.tempProductInfo,
    loadedAttributes: (state) => state.tempProductInfo,
    loadedProducts: (state) => state.tempProductInfo,
    productDetail: (state) => state.tempProductInfo,
    success: (state) => state.tempProductInfo,
    error: (state) => state.tempProductInfo,
  );

  int? get currentCategoryId => mapOrNull(
    loadedCategories: (state) => state.currentCategoryId,
  );
}
