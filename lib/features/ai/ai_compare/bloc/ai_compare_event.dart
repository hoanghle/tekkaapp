part of 'ai_compare_bloc.dart';

@freezed
class AiCompareEvent with _$AiCompareEvent {
  const factory AiCompareEvent.started(int categoryId) = _Started;
  const factory AiCompareEvent.selectCategory(int categoryId) = _SelectCategory;
  const factory AiCompareEvent.selectSubCategory(int subCategoryId) =
      _SelectSubCategory;
  const factory AiCompareEvent.selectProducts(List<Product> products) =
      _SelectProducts;
  const factory AiCompareEvent.compare({
    required List<Product> products,
    String? aiInstruction,
  }) = _Compare;
}
