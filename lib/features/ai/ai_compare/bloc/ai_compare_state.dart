part of 'ai_compare_bloc.dart';

@freezed
class AiCompareState with _$AiCompareState {
  const factory AiCompareState.initial() = Initial;
  const factory AiCompareState.loading() = Loading;
  const factory AiCompareState.loaded({
    @Default([]) List<Category> subCategories,
    @Default([]) List<Product> products,
    @Default([]) List<Product> selectedProducts,
    Category? selectedCategory,
    Category? selectedSubCategory,
    @Default([]) List<ProductCompareResponse> productCompareResponses,
    @Default("") String aiMessage,
    String? message,
    @Default(false) bool isComparing,
    @Default(false) bool isCompareSuccess,
  }) = Loaded;
  const factory AiCompareState.success() = Success;
  const factory AiCompareState.error(String errorMessage) = Error;

  const AiCompareState._();

  List<Category> get subCategories => mapOrNull(loaded: (value) => value.subCategories) ?? [];
  List<Product> get products => mapOrNull(loaded: (value) => value.products) ?? [];
  List<Product> get selectedProducts => mapOrNull(loaded: (value) => value.selectedProducts) ?? [];
  Category? get selectedCategory => mapOrNull(loaded: (value) => value.selectedCategory);
  Category? get selectedSubCategory => mapOrNull(loaded: (value) => value.selectedSubCategory);
  String? get message => mapOrNull(loaded: (value) => value.message);
  bool get isComparing => mapOrNull(loaded: (value) => value.isComparing) ?? false;
  List<ProductCompareResponse> get productCompareResponses => mapOrNull(loaded: (value) => value.productCompareResponses) ?? [];
  String get aiMessage => mapOrNull(loaded: (value) => value.aiMessage) ?? "";
  bool get isCompareSuccess => mapOrNull(loaded: (value) => value.isCompareSuccess) ?? false;
}
