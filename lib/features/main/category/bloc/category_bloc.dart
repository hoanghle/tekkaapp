import 'dart:async';
import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../models/attribute/attribute_model.dart';
import '../../../../models/category/category_model.dart';
import '../../../../models/product/product_model.dart';
import '../../../../models/product/product_temp_info.dart';
import '../../../../models/variant_option/product_variant_temp_model.dart';
import '../../../../models/variant_option/variant_option_temp_model.dart';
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
    on<_CreateCategory>(_handleCreateCategory);
    on<_DeleteCategory>(_handleDeleteCategory);
    on<_AddAttributeToCategory>(_handleAddAttributeToCategory);
    on<_NameChanged>(_handleNameChanged);
    on<_ParentChanged>(_handleParentChanged);
    on<_AttributeToggled>(_handleAttributeToggled);
    on<_SearchAttributes>(_handleSearchAttributes);
    on<_GetAllProducts>(_handleGetAllProducts);
    on<_GetProductsByCategory>(_handleGetProductsByCategory);
    on<_GetProductById>(_handleGetProductById);
    on<_CreateProduct>(_handleCreateProduct);
    on<_AddAttributesToProduct>(_handleAddAttributesToProduct);
    on<_CreateFullProduct>(_handleCreateFullProduct);
    on<_SaveTempInfo>(_handleSaveTempInfo);
    on<_AddVariantTemp>(_handleAddVariantTemp);
    on<_RemoveVariantTemp>(_handleRemoveVariantTemp);
    on<_CreateVariant>(_handleCreateVariant);
    on<_CreateFullProductWithVariants>(_handleCreateFullProductWithVariants);
    on<_UploadImage>(_handleUploadImage);
    on<_PickImage>(_handlePickImage);
    on<_CompleteAddAttributes>(_handleCompleteAddAttributes);
    on<_SubmitFullProduct>(_handleSubmitFullProduct);
    on<_GetAllCategoriesAndProducts>(_handleGetAllCategoriesAndProducts);
    on<_GenerateVariantsAuto>(_handleGenerateVariantsAuto);
  }
  FutureOr<void> _handleGetAllCategoriesAndProducts(
    _GetAllCategoriesAndProducts event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryState.loading());

    try {
      final categories = await _usecases.getAllCategories();
      final products = await _usecases.getAllProducts();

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

      emit(CategoryState.loadedCategories(
        categories: categories,
        parentCategories: parentCategories,
        subCategories: subCategories,
        tempProductInfo: state.tempProductInfo,
      ));
    } catch (e) {
      emit(CategoryState.error(
        message: "Lỗi khi tải danh mục: $e",
        tempProductInfo: state.tempProductInfo,
      ));
    }
  }

  FutureOr<void> _handleCreateCategory(
    _CreateCategory event,
    Emitter<CategoryState> emit,
  ) async {
    final oldCategories = state.categories ?? [];
    final oldSelectedParentId = state.selectedParentId;

    if (event.name.trim().isEmpty) {
      emit(const CategoryState.error(
          message: "Tên danh mục không const được để trống"));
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

    final categoryId = await _usecases.createCategory(body);

    if (categoryId != null) {
      emit(CategoryState.createdCategory(
          message: "Tạo danh mục thành công", categoryId: categoryId));
    } else {
      emit(const CategoryState.error(message: "Tạo danh mục thất bại"));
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
      emit((state as Initial).copyWith(name: event.name, nameError: null));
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

  FutureOr<void> _handleGetAllProducts(
    _GetAllProducts event,
    Emitter<CategoryState> emit,
  ) async {
    print("_handleGetAllProducts called");

    final oldCategories = state.categories ?? [];
    final oldParentCats = state.parentCategories ?? [];
    final oldSubCats = state.subCategories ?? [];
    final oldSelectedParentId = state.selectedParentId;

    final products = await _usecases.getAllProducts();

    // không emit loadedCategories mới mà emit lại dựa trên state cũ
    if (state is LoadedCategories) {
      final current = state as LoadedCategories;
      emit(current.copyWith(
        products: products,
        selectedParentId: oldSelectedParentId,
      ));
    } else {
      emit(CategoryState.loadedCategories(
        categories: oldCategories,
        parentCategories: oldParentCats,
        subCategories: oldSubCats,
        selectedParentId: oldSelectedParentId,
        products: products,
      ));
    }

    print(" _handleGetAllProducts completed: ${products.length} sản phẩm");
  }

  FutureOr<void> _handleCreateProduct(
    _CreateProduct event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryState.loading(message: "Đang upload ảnh..."));
    String imageUrl = event.image;
    if (File(event.image).existsSync()) {
      final uploadedUrl = await _usecases.uploadImage(File(event.image));
      if (uploadedUrl != null) {
        imageUrl = uploadedUrl;
      } else {
        emit(const CategoryState.error(message: "Upload ảnh thất bại"));
        return;
      }
    }
    emit(const CategoryState.loading(message: "Đang tạo sản phẩm..."));

    final id = await _usecases.createProduct(
      name: event.name,
      price: event.price,
      amount: event.amount,
      discount: event.discount,
      description: event.description,
      categoryId: event.categoryId,
      image: imageUrl,
    );

    if (id != null) {
      emit(const CategoryState.success(message: "Tạo sản phẩm thành công"));
    } else {
      emit(const CategoryState.error(message: "Không thể tạo sản phẩm"));
    }
  }

  FutureOr<void> _handleAddAttributesToProduct(
    _AddAttributesToProduct event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryState.loading());
    final success = await _usecases.addAttributesToProduct(
      productId: event.productId,
      attributes: event.attributes,
    );

    if (success) {
      emit(const CategoryState.success(message: "Thêm thuộc tính thành công"));
    } else {
      emit(const CategoryState.error(message: "Thêm thuộc tính thất bại"));
    }
  }

  FutureOr<void> _handleSaveTempInfo(
    _SaveTempInfo event,
    Emitter<CategoryState> emit,
  ) async {
    final tempInfo = ProductTempInfo(
      name: event.name,
      price: event.price,
      amount: event.amount,
      discount: event.discount,
      description: event.description,
      categoryId: event.categoryId,
      imageUrl: event.image,
    );
    final newState = state.map(
      // Xử lý tất cả các state một cách tường minh
      initial: (s) => s.copyWith(tempProductInfo: tempInfo),
      loading: (s) => s.copyWith(tempProductInfo: tempInfo),
      loadedCategories: (s) => s.copyWith(tempProductInfo: tempInfo),
      loadedProducts: (s) => s.copyWith(tempProductInfo: tempInfo),
      productDetail: (s) => s.copyWith(tempProductInfo: tempInfo),
      success: (s) => s.copyWith(tempProductInfo: tempInfo),
      error: (s) => s.copyWith(tempProductInfo: tempInfo),
      createdCategory: (s) => state, // Không cần cập nhật tempProductInfo ở đây
      loadedAttributes: (s) => s.copyWith(
        tempProductInfo: tempInfo,
        attributes: s.attributes,
        selectedAttributeIds: s.selectedAttributeIds,
        searchQuery: s.searchQuery,
        tempAttributes: s.tempAttributes,
      ),
    );

    emit(newState);
    // emit(
    //   state.maybeMap(
    //     initial: (state) => state.copyWith(tempProductInfo: tempInfo),
    //     loadedCategories: (state) => state.copyWith(tempProductInfo: tempInfo),
    //     loadedAttributes: (state) => state.copyWith(
    //       tempProductInfo: tempInfo,
    //       attributes: state.attributes,
    //       selectedAttributeIds: state.selectedAttributeIds,
    //       searchQuery: state.searchQuery,
    //       tempAttributes: state.tempAttributes,
    //     ),
    //     orElse: () => state,
    //   ),
    // );


    // state.maybeWhen(
    //   loadedAttributes:
    //       (attributes, selectedIds, searchQuery, currentTempInfo, tempAttrs) {
    //     emit(CategoryState.loadedAttributes(
    //       attributes,
    //       selectedAttributeIds: selectedIds,
    //       searchQuery: searchQuery,
    //       tempProductInfo: tempInfo,
    //       tempAttributes: tempAttrs,
    //     ));
    //   },
    //   orElse: () {
    //     emit(CategoryState.initial(
    //       name: state.name,
    //       selectedParentId: state.selectedParentId,
    //       nameError: state.nameError,
    //       categories: state.categories ?? [],
    //       parentCategories: state.parentCategories ?? [],
    //       subCategories: state.subCategories ?? [],
    //       products: state.products ?? [],
    //       tempProductInfo: tempInfo,
    //       variantTemps: state.variantTemps,
    //     ));
    //   },
    // );
  }

  FutureOr<void> _handleUploadImage(
    _UploadImage event,
    Emitter<CategoryState> emit,
  ) async {
    final currentTemp = state.tempProductInfo ?? ProductTempInfo();

    final updatedTemp = currentTemp.copyWith(
      imageUrl: event.image.path,
      categoryId: state.selectedParentId ?? 0,
    );

    emit(CategoryState.initial(
      name: state.name,
      selectedParentId: state.selectedParentId,
      nameError: state.nameError,
      categories: state.categories ?? [],
      products: state.products ?? [],
      tempProductInfo: updatedTemp,
    ));
  }

  Future<void> _handleGetAttributesByCategory(
    _GetAttributesByCategory event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryState.loading());
    try {
      final attributes =
          await _usecases.getAttributesByCategory(event.categoryId);
      emit(LoadedAttributes(
        attributes,
        selectedAttributeIds: const [],
        searchQuery: '',
        tempProductInfo: state.tempProductInfo,
      ));
    } catch (e) {
      emit(CategoryState.error(
          message: "Lỗi khi tải thuộc tính theo danh mục: $e"));
    }
  }

  Future<void> _handleCreateFullProduct(
    _CreateFullProduct event,
    Emitter<CategoryState> emit,
  ) async {
    print('_handleCreateFullProduct');

    emit(const CategoryState.loading(message: "Đang upload ảnh..."));

    String imageUrl = event.tempInfo.imageUrl ?? "";
    if (File(imageUrl).existsSync()) {
      final uploadedUrl = await _usecases.uploadImage(File(imageUrl));

      if (uploadedUrl != null) {
        imageUrl = uploadedUrl;
        final updatedTemp = event.tempInfo.copyWith(imageUrl: imageUrl);
        emit(CategoryState.initial(
          name: state.name,
          selectedParentId: state.selectedParentId,
          nameError: state.nameError,
          categories: state.categories ?? [],
          parentCategories: state.parentCategories ?? [],
          subCategories: state.subCategories ?? [],
          products: state.products ?? [],
          tempProductInfo: updatedTemp,
          variantTemps: state.variantTemps,
        ));
      } else {
        emit(const CategoryState.error(message: "Upload ảnh thất bại"));
        return;
      }
    }
    emit(const CategoryState.loading(message: "Đang tạo sản phẩm..."));

    try {
      final id = await _usecases.createProduct(
        name: event.tempInfo.name,
        price: event.tempInfo.price,
        amount: event.tempInfo.amount,
        discount: event.tempInfo.discount,
        description: event.tempInfo.description,
        categoryId: event.tempInfo.categoryId,
        image: imageUrl,
      );

      if (id == null) {
        emit(const CategoryState.error(message: "Không thể tạo sản phẩm"));
        return;
      }

      final success = await _usecases.addAttributesToProduct(
        productId: id,
        attributes: event.attributes,
      );

      if (success) {
        emit(const CategoryState.success(message: "Tạo sản phẩm thành công!"));
      } else {
        emit(const CategoryState.error(message: "Thêm thuộc tính thất bại"));
      }
    } catch (e) {
      emit(CategoryState.error(message: e.toString()));
    }
  }

  Future<void> _handlePickImage(
    _PickImage event,
    Emitter<CategoryState> emit,
  ) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    final dir = await getApplicationDocumentsDirectory();
    final newPath = '${dir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';
    final newFile = await File(newPath).writeAsBytes(bytes);

    final updatedTemp = (state.tempProductInfo ?? ProductTempInfo())
        .copyWith(imageUrl: newFile.path);

    emit(CategoryState.initial(
      name: state.name,
      selectedParentId: state.selectedParentId,
      nameError: state.nameError,
      categories: state.categories ?? [],
      parentCategories: state.parentCategories ?? [],
      subCategories: state.subCategories ?? [],
      products: state.products ?? [],
      tempProductInfo: updatedTemp,
      variantTemps: state.variantTemps,
    ));
  }

  FutureOr<void> _handleAddVariantTemp(
    _AddVariantTemp event,
    Emitter<CategoryState> emit,
  ) async {
    final newList = [...state.variantTemps, event.variant];

    state.maybeMap(
      initial: (s) => emit(s.copyWith(variantTemps: newList)),
      orElse: () => emit(CategoryState.initial(
        name: state.name,
        selectedParentId: state.selectedParentId,
        nameError: state.nameError,
        categories: state.categories ?? [],
        parentCategories: state.parentCategories ?? [],
        subCategories: state.subCategories ?? [],
        products: state.products ?? [],
        tempProductInfo: state.tempProductInfo,
        variantTemps: newList,
      )),
    );
  }

  FutureOr<void> _handleRemoveVariantTemp(
    _RemoveVariantTemp event,
    Emitter<CategoryState> emit,
  ) async {
    final newList = List<ProductVariantTemp>.from(state.variantTemps);
    if (event.index >= 0 && event.index < newList.length)
      newList.removeAt(event.index);

    state.maybeMap(
      initial: (s) => emit(s.copyWith(variantTemps: newList)),
      orElse: () => emit(CategoryState.initial(
        name: state.name,
        selectedParentId: state.selectedParentId,
        nameError: state.nameError,
        categories: state.categories ?? [],
        parentCategories: state.parentCategories ?? [],
        subCategories: state.subCategories ?? [],
        products: state.products ?? [],
        tempProductInfo: state.tempProductInfo,
        variantTemps: newList,
      )),
    );
  }

  FutureOr<void> _handleCreateVariant(
    _CreateVariant event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryState.loading(message: "Đang tạo biến thể..."));

    try {
      final success = await _usecases.createVariant(
        event.productId,
        event.sku,
        event.price,
        event.amount,
        event.options,
      );

      if (success) {
        emit(const CategoryState.success(message: "Tạo biến thể thành công!"));
      } else {
        emit(const CategoryState.error(message: "Tạo biến thể thất bại!"));
      }
    } catch (e) {
      emit(CategoryState.error(message: "Lỗi khi tạo biến thể: $e"));
    }
  }

  Future<void> _handleCreateFullProductWithVariants(
    _CreateFullProductWithVariants event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryState.loading(message: "Đang upload ảnh"));

    String imageUrl = event.tempInfo.imageUrl ?? "";
    if (File(imageUrl).existsSync()) {
      final uploadedUrl = await _usecases.uploadImage(File(imageUrl));
      if (uploadedUrl != null) {
        imageUrl = uploadedUrl;
      } else {
        emit(const CategoryState.error(message: "Upload ảnh thất bại"));
        return;
      }
    }

    emit(const CategoryState.loading(
        message: "Đang tạo sản phẩm và biến thể..."));

    try {
      final id = await _usecases.createProduct(
        name: event.tempInfo.name,
        price: event.tempInfo.price,
        amount: event.tempInfo.amount,
        discount: event.tempInfo.discount,
        description: event.tempInfo.description,
        categoryId: event.tempInfo.categoryId,
        image: imageUrl ?? "",
      );

      if (id == null) {
        emit(const CategoryState.error(message: "Không thể tạo sản phẩm"));
        return;
      }

      final attrSuccess = await _usecases.addAttributesToProduct(
        productId: id,
        attributes: event.attributes,
      );
      if (!attrSuccess) {
        emit(const CategoryState.error(message: "Thêm thuộc tính thất bại"));
        return;
      }

      for (final v in event.variants) {
        await _usecases.createVariant(
          id,
          v.sku,
          v.price,
          v.amount,
          v.options
              .map((o) => {
                    "attribute_id": o.attributeId,
                    "value": o.value,
                  })
              .toList(),
        );
      }

      emit(const CategoryState.success(
          message: "Tạo sản phẩm + biến thể thành công!"));
    } catch (e) {
      emit(CategoryState.error(message: e.toString()));
    }
  }

  FutureOr<void> _handleCompleteAddAttributes(
    _CompleteAddAttributes event,
    Emitter<CategoryState> emit,
  ) async {
    final currentState = state;
    if (currentState is! LoadedAttributes) return;

    final selectedIds = currentState.selectedAttributeIds;
    final attributes = event.controllers.entries
        .where((e) =>
            selectedIds.contains(e.key) && e.value.text.trim().isNotEmpty)
        .map((e) => {
              "attribute_id": e.key,
              "value": e.value.text.trim(),
            })
        .toList();

    if (attributes.isEmpty) {
      emit(const CategoryState.error(
          message: "Vui lòng nhập ít nhất một thuộc tính hợp lệ!"));
      return;
    }

    emit(CategoryState.loadedAttributes(
      currentState.attributes,
      selectedAttributeIds: selectedIds,
      searchQuery: currentState.searchQuery,
      tempProductInfo: event.tempInfo,
      tempAttributes: attributes,
    ));
  }

  Future<void> _handleSubmitFullProduct(
    _SubmitFullProduct event,
    Emitter<CategoryState> emit,
  ) async {
    String? tempAttrsLog;
    state.maybeWhen(
      loadedAttributes: (_, __, ___, ____, tempAttrs) {
        tempAttrsLog = tempAttrs?.toString();
      },
      orElse: () => tempAttrsLog = "null (not LoadedAttributes)",
    );
    final temp = state.tempProductInfo;
    List<Map<String, dynamic>> attrs = [];
    state.maybeWhen(
      loadedAttributes:
          (attributes, selectedIds, searchQuery, tempInfo, tempAttrs) {
        print('- attributes: $attributes');
        print('- selectedIds: $selectedIds');
        print('- tempAttrs: $tempAttrs');

        if (tempAttrs != null && tempAttrs.isNotEmpty) {
          print('Using tempAttrs: $tempAttrs');
          attrs = tempAttrs;
        } else if (selectedIds.isNotEmpty) {
          attrs = selectedIds.map((id) {
            final attr = attributes.firstWhere((a) => a.id == id);
            return {
              'attribute_id': attr.id,
              'name': attr.name,
              'value': '',
            };
          }).toList();
        }
      },
      orElse: () {
        print('In orElse - state type: ${state.runtimeType}');
        state.maybeWhen(
          loadedAttributes: (_, __, ___, ____, tempAttrs) {
            print('Found tempAttrs in maybeWhen: $tempAttrs');
            attrs = tempAttrs ?? [];
          },
          orElse: () {
            print('No attributes found in current state');
          },
        );
      },
    );

    final variants = state.variantTemps;

    if (temp == null) {
      emit(const CategoryState.error(message: "Thiếu thông tin sản phẩm"));
      return;
    }
    if (variants.isNotEmpty) {
      if (variants.any((v) => v.options.isEmpty)) {
        emit(const CategoryState.error(
            message:
                "Vui lòng thêm giá trị cho tất cả các thuộc tính bắt buộc trong biến thể"));
        return;
      }
      if (attrs.isEmpty) {
        print('No attributes found, extracting from variants...');
        final Set<Map<String, dynamic>> uniqueAttrs = {};

        for (final variant in variants) {
          for (final option in variant.options) {
            uniqueAttrs.add({
              'attribute_id': option.attributeId,
              'name': 'Attribute ${option.attributeId}',
              'value': option.value,
            });
          }
        }

        attrs = uniqueAttrs.toList();
        print('Extracted attrs from variants: $attrs');
      }

      add(CategoryEvent.createFullProductWithVariants(
        tempInfo: temp,
        attributes: attrs,
        variants: variants,
      ));
    } else {
      print('No variants, checking attributes...');
      if (attrs.isEmpty) {
        final errorMsg = "Vui lòng thêm ít nhất một thuộc tính hoặc biến thể";
        print(errorMsg);
        emit(CategoryState.error(message: errorMsg));
        return;
      }
      add(CategoryEvent.createFullProduct(tempInfo: temp, attributes: attrs));
    }
  }

  FutureOr<void> _handleGetProductsByCategory(
    _GetProductsByCategory event,
    Emitter<CategoryState> emit,
  ) async {
    final oldCategories = state.categories ?? [];
    final oldParentCats = state.parentCategories ?? [];
    final oldSubCats = state.subCategories ?? [];

    try {
      final products = await _usecases.getProductsByCategory(event.categoryId);

      emit(CategoryState.initial(
        categories: oldCategories,
        parentCategories: oldParentCats,
        subCategories: oldSubCats,
        selectedParentId: event.categoryId,
        products: products,
      ));
    } catch (e) {
      emit(CategoryState.error(
        message: "Không thể tải sản phẩm: $e",
        tempProductInfo: state.tempProductInfo,
      ));
    }
  }

  Future<void> _handleGetProductById(
    _GetProductById event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryState.loading(message: "Đang tải sản phẩm..."));

    try {
      final product = await _usecases.getProductById(event.id);

      if (product == null) {
        emit(const CategoryState.error(message: "Không tìm thấy sản phẩm"));
        return;
      }

      final Map<String, String> specs = {};

      if (product.attributes != null) {
        for (final attr in product.attributes!) {
          if (attr.attribute != null && (attr.value?.isNotEmpty ?? false)) {
            specs[attr.attribute!.name] = attr.value!;
          }
        }
      }

      if (product.variants != null) {
        for (final variant in product.variants!) {
          if (variant.options != null) {
            for (final opt in variant.options!) {
              if (opt.attribute != null && (opt.value?.isNotEmpty ?? false)) {
                specs[opt.attribute!.name] = opt.value!;
              }
            }
          }
        }
      }

      emit(CategoryState.productDetail(
        product: product,
        specs: specs,
      ));
    } catch (e) {
      emit(CategoryState.error(message: "Lỗi khi tải sản phẩm: $e"));
    }
  }
  Future<void> _handleGenerateVariantsAuto(
      _GenerateVariantsAuto event,
      Emitter<CategoryState> emit,
      ) async {
    try {
      final variants = <ProductVariantTemp>[];

      // Trường hợp chỉ có 1 thuộc tính
      if (event.attr2Id == null || event.attr2Values.isEmpty) {
        for (final v1 in event.attr1Values) {
          variants.add(ProductVariantTemp(
            productId: 0,
            sku: "${event.skuPrefix}${v1.toLowerCase()}",
            price: 0,
            amount: 0,
            options: [
              VariantOptionTemp(attributeId: event.attr1Id, value: v1),
            ],
          ));
        }
      } else {
        // 2 thuộc tính
        for (final v1 in event.attr1Values) {
          for (final v2 in event.attr2Values) {
            variants.add(ProductVariantTemp(
              productId: 0,
              sku: "${event.skuPrefix}${v1.toLowerCase()}-${v2.toLowerCase()}",
              price: 0,
              amount: 0,
              options: [
                VariantOptionTemp(attributeId: event.attr1Id, value: v1),
                VariantOptionTemp(attributeId: event.attr2Id!, value: v2),
              ],
            ));
          }
        }
      }

      final currentList = List<ProductVariantTemp>.from(state.variantTemps);
      currentList.addAll(variants);

      if (state is Initial) {
        emit((state as Initial).copyWith(variantTemps: currentList));
      }
    } catch (e) {
      emit(CategoryState.error(message: "Lỗi sinh biến thể tự động: $e"));
    }
  }
}
