import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../models/attribute/attribute_model.dart';
import '../../../models/category/category_model.dart';
import '../../../usecases/category_usecase.dart';

part 'category_event.dart';
part 'category_state.dart';
part 'category_bloc.freezed.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  final CategoryUsecases _usecases = CategoryUsecases();

  CategoryBloc() : super(const CategoryState.initial()) {
    on<_GetAllCategories>(_handleGetAllCategories);
    on<_GetAllAttributes>(_handleGetAllAttributes);
    on<_CreateCategory>(_handleCreateCategory);
    on<_DeleteCategory>(_handleDeleteCategory);
    on<_AddAttributeToCategory>(_handleAddAttributeToCategory);
    on<_NameChanged>(_handleNameChanged);
    on<_ParentChanged>(_handleParentChanged);
    on<_AttributeToggled>(_handleAttributeToggled);
    on<_SearchAttributes>(_handleSearchAttributes);

  }
  FutureOr<void> _handleGetAllCategories(
    _GetAllCategories event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryState.loading());
    final categories = await _usecases.getAllCategories();
    final selectedParentId = state.selectedParentId;
    emit(CategoryState.loaded(categories));
    emit(CategoryState.initial(
      selectedParentId: selectedParentId,
      categories: categories,
    ));
  }

  FutureOr<void> _handleCreateCategory(
    _CreateCategory event,
    Emitter<CategoryState> emit,
  ) async {
    final oldCategories = state.categories ?? [];
    final oldSelectedParentId = state.selectedParentId;

    if (event.name.trim().isEmpty) {
      emit(const CategoryState.error("Tên danh mục không const được để trống"));
      await Future.delayed(const Duration(milliseconds: 50));
      emit(CategoryState.initial(
        nameError: "Tên danh mục không được để trống",
        selectedParentId: oldSelectedParentId,
        categories: oldCategories,
      ));
      return;
    }
    emit(const CategoryState.loading());
    final body = {
      "name": event.name,
      "image_url": event.imageUrl,
      "parent_id": event.parentId,
    };

    final categoryId = await _usecases.createCategory(body); // ✅ nhận id thật

    if (categoryId != null) {
      emit(CategoryState.created("Tạo danh mục thành công", categoryId: categoryId));
    } else {
      emit(const CategoryState.error("Tạo danh mục thất bại"));
    }
    // final success = await _usecases.createCategory(body);
    // if (success) {
    //   emit(const CategoryState.created("Tạo danh mục thành công", categoryId: event.parentId));
    // } else {
    //   emit(const CategoryState.error("Tạo danh mục thất bại"));
    // }
  }

  FutureOr<void> _handleDeleteCategory(
    _DeleteCategory event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryState.loading());
    final success = await _usecases.deleteCategory(event.id);
    if (success) {
      emit(const CategoryState.success("Xóa danh mục thành công!"));
    } else {
      emit(const CategoryState.error("Xóa danh mục thất bại"));
    }
  }

  FutureOr<void> _handleAddAttributeToCategory(
    _AddAttributeToCategory event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryState.loading());
    final success = await _usecases.addAttribute(
      event.categoryId,
      [event.attributeId],
    );
    if (success) {
      emit(const CategoryState.success("Thêm thuộc tính thành công!"));
    } else {
      emit(const CategoryState.error("Thêm thuộc tính thất bại"));
    }
  }

  FutureOr<void> _handleNameChanged(
      _NameChanged event,
      Emitter<CategoryState> emit,
      ) async {
    if (state is Initial) {
      emit((state as Initial).copyWith(name: event.name, nameError: null));
    }
  }

  FutureOr<void> _handleParentChanged(
      _ParentChanged event,
      Emitter<CategoryState> emit,
      ) async {
    final categories = state.categories ?? [];
    emit(CategoryState.initial(
      selectedParentId: event.parentId,
      categories: categories,
    ));
  }
  FutureOr<void> _handleGetAllAttributes(
      _GetAllAttributes event,
      Emitter<CategoryState> emit,
      ) async {
    emit(const CategoryState.loading());
    final attributes = await _usecases.getAllAttributes();
    emit(CategoryState.loadedAttributes(attributes));
  }
  FutureOr<void> _handleAttributeToggled(
      _AttributeToggled event,
      Emitter<CategoryState> emit,
      ) async {
    if (state is LoadedAttributes) {
      final current = (state as LoadedAttributes);
      final ids = List<int>.from(current.selectedAttributeIds);

      if (ids.contains(event.attributeId)) {
        ids.remove(event.attributeId);
      } else {
        ids.add(event.attributeId);
      }

      emit(current.copyWith(selectedAttributeIds: ids));

    }
  }
  FutureOr<void> _handleSearchAttributes(
      _SearchAttributes event,
      Emitter<CategoryState> emit,
      ) async {
    if (state is LoadedAttributes) {
      final current = state as LoadedAttributes;
      emit(current.copyWith(searchQuery: event.query));
    }
  }
}
