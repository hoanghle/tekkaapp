part of 'category_bloc.dart';

@freezed
class CategoryState with _$CategoryState {
  const factory CategoryState.initial({
    String? name,
    int? selectedParentId,
    String? nameError,
    @Default([]) List<Category> categories,
  }) = Initial;
  const factory CategoryState.loading() = Loading;
  const factory CategoryState.loaded(List<Category> categories) = Loaded;
  const factory CategoryState.success(String message) = Success;
  const factory CategoryState.created(String message, {required int categoryId}) = Created;
  const factory CategoryState.error(String message) = Error;
  const factory CategoryState.loadedAttributes(List<Attribute> attributes, {@Default([]) List<int> selectedAttributeIds, @Default('') String searchQuery}) = LoadedAttributes;

  const CategoryState._();

  String? get nameError => mapOrNull(initial: (value) => value.nameError);
  String? get name => mapOrNull(initial: (value) => value.name);
  int? get selectedParentId => mapOrNull(initial: (value) => value.selectedParentId);
  List<Category>? get categories => whenOrNull(
    initial: (name, selectedParentId, nameError, categories) => categories,
    loaded: (categories) => categories,
  );
}
