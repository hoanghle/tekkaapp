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
    String? message,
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
}
