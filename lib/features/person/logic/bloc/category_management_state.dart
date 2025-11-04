part of 'category_management_bloc.dart';

@freezed
class CategoryManagementState with _$CategoryManagementState {
  const factory CategoryManagementState.initial() = Initial;
  const factory CategoryManagementState.loading() = Loading;
  const factory CategoryManagementState.loaded({
    @Default({}) Map<int?, List<Category>> categoryTree,
    @Default([]) List<Category> categories,
    @Default([]) List<Category> subCategories,
    @Default(false) bool isLoading,
    String? message,
  }) = Loaded;
  const factory CategoryManagementState.error(String errorMessage) = Error;

  const CategoryManagementState._();

  List<Category> get categories => mapOrNull(loaded: (s) => s.categories) ?? [];
  List<Category> get subCategories => mapOrNull(loaded: (s) => s.subCategories) ??
      [];
  Map<int?, List<Category>> get categoryTree => mapOrNull(loaded: (s) => s.categoryTree) ?? {};
  String? get message => mapOrNull(loaded: (s) => s.message);
  bool get isLoading => mapOrNull(loaded: (s) => s.isLoading) ?? false;
}
