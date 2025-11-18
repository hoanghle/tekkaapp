import 'dart:async';
import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../models/attribute/attribute_model.dart';
import '../../../../models/category/category_model.dart';
import '../../../../models/product/product_model.dart';
import '../../../../models/product/product_temp_info.dart';
import '../../../../models/variant_option/product_variant_temp_model.dart';
import '../../../../models/variants/variant_model.dart';
import '../../../../usecases/category_usecase.dart';

part 'category_event.dart';
part 'category_state.dart';
part 'category_bloc.freezed.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  final CategoryUsecases _usecases = CategoryUsecases();

  CategoryBloc() : super(const CategoryState.initial()) {
    on<_GetAllCategories>(_handleGetAllCategories);
    on<_GetAllAttributes>(_handleGetAllAttributes);
    on<_GetAttributesByCategory>(_handleGetAttributesByCategory);
    on<_AddAttributeToCategory>(_handleAddAttributeToCategory);
    on<_NameChanged>(_handleNameChanged);
    on<_ParentChanged>(_handleParentChanged);
    on<_AttributeToggled>(_handleAttributeToggled);
    on<_VariantAttr1Changed>(_handleVariantAttr1Changed);
    on<_VariantAttr2Changed>(_handleVariantAttr2Changed);
    on<_SearchAttributes>(_handleSearchAttributes);
    on<_GetAllCategoriesAndProducts>(_handleGetAllCategoriesAndProducts);
    on<_SaveTempCategoryInfo>(_handleSaveTempCategoryInfo);
    on<_CreateFullCategory>(_handleCreateFullCategory);
  }
  FutureOr<void> _handleGetAllCategoriesAndProducts(
    _GetAllCategoriesAndProducts event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryState.loading());

    try {
      final categories = await _usecases.getAllCategories();
      final products = await _usecases.getAllProducts();
      print('Categories loaded: ${categories.length}');
      print('Products loaded: ${products.length}');

      final parentCategories = categories
          .where((c) => c.parentId == null || c.parentId == 0)
          .toList();
      final subCategories = categories
          .where((c) => c.parentId != null && c.parentId != 0)
          .toList();

      emit(CategoryState.loadedCategories(
        categories: categories,
        parentCategories: parentCategories,
        subCategories: subCategories,
        products: products,
      ));
    } catch (e) {
      emit(
          CategoryState.error(message: "Lỗi khi tải danh mục và sản phẩm: $e"));
    }
  }

  FutureOr<void> _handleGetAllCategories(
    _GetAllCategories event,
    Emitter<CategoryState> emit,
  ) async {
    print("_handleGetAllCategories");

    try {
      final categories = await _usecases.getAllCategories();
      print("categories length: ${categories.length}");

      final parentCategories = categories
          .where((c) => c.parentId == null || c.parentId == 0)
          .toList();

      final subCategories = categories
          .where((c) => c.parentId != null && c.parentId != 0)
          .toList();

      // If current state is LoadedAttributes, preserve it with updated categories
      if (state is LoadedAttributes) {
        final currentState = state as LoadedAttributes;
        emit(currentState.copyWith(
          categories: categories,
          parentCategories: parentCategories,
          subCategories: subCategories,
          products: [],
        ));
      } else {
        emit(CategoryState.loadedCategories(
          categories: categories,
          parentCategories: parentCategories,
          subCategories: subCategories,
          tempProductInfo: state.tempProductInfo,
        ));
      }
    } catch (e) {
      emit(CategoryState.error(
        message: "Lỗi khi tải danh mục: $e",
        tempProductInfo: state.tempProductInfo,
      ));
    }
  }


  FutureOr<void> _handleDeleteCategory(
    _DeleteCategory event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryState.loading());
    final success = await _usecases.deleteCategory(event.id);
    if (success) {
      emit(const CategoryState.success(message: "Xóa danh mục thành công!"));
    } else {
      emit(const CategoryState.error(message: "Xóa danh mục thất bại"));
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
      emit(const CategoryState.success(message: "Thêm thuộc tính thành công!"));
    } else {
      emit(const CategoryState.error(message: "Thêm thuộc tính thất bại"));
    }
  }

  FutureOr<void> _handleNameChanged(
    _NameChanged event,
    Emitter<CategoryState> emit,
  ) async {
    if (state is Initial) {
      emit((state as Initial).copyWith(
        name: event.name,
        nameError: null,
        tempCategoryName: event.name,
      ));
    }
  }

  FutureOr<void> _handleParentChanged(
    _ParentChanged event,
    Emitter<CategoryState> emit,
  ) async {
    final categories = state.categories ?? [];
    final parentCats = state.parentCategories ?? [];
    final subCats = state.subCategories ?? [];
    final temp = state.tempProductInfo ?? ProductTempInfo();
    final updatedTemp = temp.copyWith(categoryId: event.parentId ?? 0);

    emit(CategoryState.initial(
      selectedParentId: event.parentId,
      categories: categories,
      parentCategories: parentCats,
      subCategories: subCats,
      products: state.products ?? [],
      tempProductInfo: updatedTemp,
      tempCategoryName: state.tempCategoryName,
      tempCategoryParentId: event.parentId,
    ));
  }

  FutureOr<void> _handleGetAllAttributes(
    _GetAllAttributes event,
    Emitter<CategoryState> emit,
  ) async {
    // Preserve existing category-related lists so other pages (e.g., Page 1)
    // still have dropdown data when navigating back from Page 2
    final savedCategories = state.categories ?? [];
    final savedParentCategories = state.parentCategories ?? [];
    final savedSubCategories = state.subCategories ?? [];
    final savedProducts = state.products ?? [];
    final savedTempProductInfo = state.tempProductInfo;

    emit(const CategoryState.loading());
    final attributes = await _usecases.getAllAttributes();

    emit(CategoryState.loadedAttributes(
      attributes,
      categories: savedCategories,
      parentCategories: savedParentCategories,
      subCategories: savedSubCategories,
      products: savedProducts,
      tempProductInfo: savedTempProductInfo,
    ));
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

  FutureOr<void> _handleVariantAttr1Changed(
    _VariantAttr1Changed event,
    Emitter<CategoryState> emit,
  ) async {
    if (state is LoadedAttributes) {
      final current = state as LoadedAttributes;
      final newAttr2 =
          current.selectedAttr2 == event.attrId ? null : current.selectedAttr2;
      emit(current.copyWith(
        selectedAttr1: event.attrId,
        selectedAttr2: newAttr2,
      ));
    }
  }

  FutureOr<void> _handleVariantAttr2Changed(
    _VariantAttr2Changed event,
    Emitter<CategoryState> emit,
  ) async {
    if (state is LoadedAttributes) {
      final current = state as LoadedAttributes;
      emit(current.copyWith(selectedAttr2: event.attrId));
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





  FutureOr<void> _handleGetAttributesByCategory(
    _GetAttributesByCategory event,
    Emitter<CategoryState> emit,
  ) async {
    try {
      final savedCategories = state.categories ?? [];
      final savedParentCategories = state.parentCategories ?? [];
      final savedSubCategories = state.subCategories ?? [];
      final savedProducts = state.products ?? [];
      final savedTempProductInfo = state.tempProductInfo;

      emit(const CategoryState.loading(message: "Đang tải thuộc tính..."));
      final attributes =
          await _usecases.getAttributesByCategory(event.categoryId);

      emit(CategoryState.loadedAttributes(
        attributes,
        selectedAttributeIds: [],
        categories: savedCategories,
        parentCategories: savedParentCategories,
        subCategories: savedSubCategories,
        products: savedProducts,
        tempProductInfo: savedTempProductInfo,
      ));
    } catch (e) {
      print('Error in _handleGetAttributesByCategory: $e');
      emit(CategoryState.error(message: "Lỗi tải thuộc tính: $e"));
    }
  }

  FutureOr<void> _handleSaveTempCategoryInfo(
    _SaveTempCategoryInfo event,
    Emitter<CategoryState> emit,
  ) async {
    print('>>> _handleSaveTempCategoryInfo called');
    print('>>> Current state categories: ${state.categories?.length ?? 0}');
    print('>>> Current state parentCategories: ${state.parentCategories?.length ?? 0}');
    
    // Validate name
    if (event.name.trim().isEmpty) {
      emit(CategoryState.initial(
        nameError: "Tên danh mục không được để trống",
        categories: state.categories ?? [],
        parentCategories: state.parentCategories ?? [],
        subCategories: state.subCategories ?? [],
        products: state.products ?? [],
        tempCategoryName: event.name,
        tempCategoryParentId: event.parentId,
      ));
      return;
    }

    // Save current categories before loading
    final savedCategories = state.categories ?? [];
    final savedParentCategories = state.parentCategories ?? [];
    final savedSubCategories = state.subCategories ?? [];
    final savedProducts = state.products ?? [];
    
    print('>>> Saved categories count: ${savedCategories.length}');
    print('>>> Saved parentCategories count: ${savedParentCategories.length}');

    // Load all attributes and navigate to page 2
    emit(const CategoryState.loading(message: "Đang tải thuộc tính..."));
    
    try {
      final attributes = await _usecases.getAllAttributes();
      
      print('>>> Emitting LoadedAttributes with ${savedCategories.length} categories');
      print('>>> Emitting LoadedAttributes with ${savedParentCategories.length} parentCategories');
      
      emit(CategoryState.loadedAttributes(
        attributes,
        selectedAttributeIds: [],
        categories: savedCategories,
        parentCategories: savedParentCategories,
        subCategories: savedSubCategories,
        products: savedProducts,
        tempCategoryName: event.name,
        tempCategoryParentId: event.parentId,
      ));
      
      print('>>> LoadedAttributes emitted successfully');
    } catch (e) {
      print('Error loading attributes: $e');
      emit(CategoryState.error(message: "Lỗi tải thuộc tính: $e"));
    }
  }

  FutureOr<void> _handleCreateFullCategory(
    _CreateFullCategory event,
    Emitter<CategoryState> emit,
  ) async {
    print('>>> _handleCreateFullCategory called');
    print('>>> name: "${event.name}"');
    print('>>> parentId: ${event.parentId}');
    print('>>> attributeIds: ${event.attributeIds}');
    
    emit(const CategoryState.loading(message: "Đang tạo danh mục..."));

    try {
      final categoryId = await _usecases.createFullCategory(
        name: event.name,
        imageUrl: event.imageUrl,
        parentId: event.parentId,
        attributeIds: event.attributeIds,
      );

      if (categoryId != null) {
        emit(const CategoryState.success(message: "Tạo danh mục thành công!"));
      } else {
        emit(const CategoryState.error(message: "Tạo danh mục thất bại"));
      }
    } catch (e) {
      print('Error creating full category: $e');
      emit(CategoryState.error(message: "Lỗi tạo danh mục: $e"));
    }
  }
}
