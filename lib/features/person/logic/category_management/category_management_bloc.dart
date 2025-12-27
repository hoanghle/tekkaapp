import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/models/category/category_model.dart';
import 'package:tekka_flutter_project/usecases/category_usecase.dart';

part 'category_management_event.dart';
part 'category_management_state.dart';
part 'category_management_bloc.freezed.dart';

class CategoryManagementBloc
    extends Bloc<CategoryManagementEvent, CategoryManagementState> {
  final CategoryUsecases _categoryUsecases = CategoryUsecases();
  CategoryManagementBloc() : super(const CategoryManagementState.initial()) {
    on<_Started>(_handleStarted);
    on<_Activate>(_handleActivate);
    on<_Unactivate>(_handleUnactivate);
    on<_Rename>(_handleRename);
  }

  FutureOr<void> _handleStarted(
    _Started event,
    Emitter<CategoryManagementState> emit,
  ) async {
    try {
      emit(const CategoryManagementState.loading());
      final List<Category> categories =
          await _categoryUsecases.getAllCategoriesByAdminRole();
      final categoryMap = convertCategoriesToMap(categories);
      emit(CategoryManagementState.loaded(
        categoryTree: categoryMap,
        categories: categories,
      ));
    } catch (e) {
      print("Error at _handleStarted: $e");
      emit(const CategoryManagementState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleActivate(
    _Activate event,
    Emitter<CategoryManagementState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        final bool isSuccess = await _categoryUsecases.updateCategory(
            id: event.id, isActive: true);
        if (isSuccess) {
          emit(loadedState.copyWith(isLoading: true));
          final List<Category> updatedCategories =
              await _categoryUsecases.getAllCategoriesByAdminRole();
          final updatedCategoryTree = convertCategoriesToMap(updatedCategories);
          emit(loadedState.copyWith(message: "Đã mở khóa danh mục", isLoading: false));
          emit(loadedState.copyWith(
            message: null,
            categoryTree: updatedCategoryTree,
            categories: updatedCategories,
          ));
          // final List<Category> updatedCategories =
          //     loadedState.categories.map((cat) {
          //   if (cat.id == event.id) {
          //     return cat.copyWith(isActive: 1);
          //   }
          //   return cat;
          // }).toList();
          // final updatedCategoryTree = convertCategoriesToMap(updatedCategories);
          // emit(loadedState.copyWith(message: "Đã mở khóa danh mục"));
          // emit(loadedState.copyWith(
          //   message: null,
          //   categoryTree: updatedCategoryTree,
          //   categories: updatedCategories,
          // ));
        } else {
          emit(loadedState.copyWith(
              message: "Đã có lỗi xảy ra, vui lòng thử lại!"));
          emit(loadedState.copyWith(message: null));
        }
      }
    } catch (e) {
      print("Error at _handleActivate: $e");
      emit(const CategoryManagementState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleUnactivate(
    _Unactivate event,
    Emitter<CategoryManagementState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        final bool isSuccess = await _categoryUsecases.updateCategory(
          id: event.id,
          isActive: false,
        );
        if (isSuccess) {
          emit(loadedState.copyWith(isLoading: true));
          final List<Category> updatedCategories =
              await _categoryUsecases.getAllCategoriesByAdminRole();
          final updatedCategoryTree = convertCategoriesToMap(updatedCategories);
          emit(loadedState.copyWith(message: "Đã vô hiệu hóa danh mục", isLoading: false));
          emit(loadedState.copyWith(
            message: null,
            categoryTree: updatedCategoryTree,
            categories: updatedCategories,
          ));
          // final List<Category> updatedCategories =
          //     loadedState.categories.map((cat) {
          //   if (cat.id == event.id) {
          //     return cat.copyWith(isActive: 0);
          //   }
          //   return cat;
          // }).toList();
          // final updatedCategoryTree = convertCategoriesToMap(updatedCategories);
          // emit(loadedState.copyWith(message: "Đã vô hiệu hóa danh mục"));
          // emit(loadedState.copyWith(
          //   message: null,
          //   categoryTree: updatedCategoryTree,
          //   categories: updatedCategories,
          // ));
        } else {
          emit(loadedState.copyWith(
              message: "Đã có lỗi xảy ra, vui lòng thử lại!"));
          emit(loadedState.copyWith(message: null));
        }
      }
    } catch (e) {
      print("Error at _handleUnactivate: $e");
      emit(const CategoryManagementState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleRename(
    _Rename event,
    Emitter<CategoryManagementState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        final bool isSuccess = await _categoryUsecases.updateCategory(
            id: event.id, name: event.name);
        if (isSuccess) {
          final List<Category> updatedCategories =
              loadedState.categories.map((cat) {
            if (cat.id == event.id) {
              return cat.copyWith(name: event.name);
            }
            return cat;
          }).toList();
          final updatedCategoryTree = convertCategoriesToMap(updatedCategories);
          emit(loadedState.copyWith(message: "Đã cập nhật tên danh mục"));
          emit(loadedState.copyWith(
            message: null,
            categoryTree: updatedCategoryTree,
            categories: updatedCategories,
          ));
        } else {
          emit(loadedState.copyWith(
              message: "Đã có lỗi xảy ra, vui lòng thử lại!"));
          emit(loadedState.copyWith(message: null));
        }
      }
    } catch (e) {
      print("Error at _handleRename: $e");
      emit(const CategoryManagementState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  Map<int?, List<Category>> convertCategoriesToMap(List<Category> categories) {
    final Map<int?, List<Category>> categoryMap = {};
    for (var cat in categories) {
      categoryMap.putIfAbsent(cat.parentId, () => []);
      categoryMap[cat.parentId]!.add(cat);
    }
    return categoryMap;
  }
}
