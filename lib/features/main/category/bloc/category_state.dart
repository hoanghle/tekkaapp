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
    ProductTempInfo? tempProductInfo,
    @Default(0) int selectedAttributesCount,
    // Temporary category creation data
    String? tempCategoryName,
    int? tempCategoryParentId,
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

  const factory CategoryState.success({
    required String message,
    ProductTempInfo? tempProductInfo,
    @Default([]) List<Product> products,
  }) = Success;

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

    //giữ dữ liệu category khi qua page 2
    @Default([]) List<Category> categories,
    @Default([]) List<Category> parentCategories,
    @Default([]) List<Category> subCategories,
    @Default([]) List<Product> products,

    //attr để tạo variant
    int? selectedAttr1,
    int? selectedAttr2,

    String? tempCategoryName,
    int? tempCategoryParentId,
  }) = LoadedAttributes;

  const CategoryState._();

  String? get nameError => mapOrNull(
        initial: (v) => v.nameError,
      );
  String? get name => mapOrNull(initial: (v) => v.name);

  int? get selectedParentId => mapOrNull(
        initial: (state) => state.selectedParentId,
        loadedCategories: (state) => state.selectedParentId,
      );

  int? get selectedChildId => mapOrNull(
      loadedCategories: (state) => state.selectedChildId);

  List<Category>? get categories => mapOrNull(
    initial: (state) => state.categories,
    loadedCategories: (state) => state.categories,
    loadedAttributes: (state) => state.categories,
  );

  List<Category>? get parentCategories => mapOrNull(
    initial: (state) => state.parentCategories,
    loadedCategories: (state) => state.parentCategories,
    loadedAttributes: (state) => state.parentCategories,
  );

  List<Category>? get subCategories => mapOrNull(
    initial: (state) => state.subCategories,
    loadedCategories: (state) => state.subCategories,
    loadedAttributes: (state) => state.subCategories,
  );

  List<Product>? get products => mapOrNull(
    initial: (state) => state.products,
    loadedAttributes: (state) => state.products,
    success: (state) => state.products,
    loadedCategories: (state) => state.products,
  );

  ProductTempInfo? get tempProductInfo => mapOrNull(
    initial: (state) => state.tempProductInfo,
    loadedCategories: (state) => state.tempProductInfo,
    loadedAttributes: (state) => state.tempProductInfo,
    success: (state) => state.tempProductInfo,
    error: (state) => state.tempProductInfo,
  );

  String? get tempCategoryName => mapOrNull(
    initial: (state) => state.tempCategoryName,
    loadedAttributes: (state) => state.tempCategoryName,
  );

  int? get tempCategoryParentId => mapOrNull(
    initial: (state) => state.tempCategoryParentId,
    loadedAttributes: (state) => state.tempCategoryParentId,
  );
}
