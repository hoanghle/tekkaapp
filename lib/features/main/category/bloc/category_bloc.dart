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
    on<_CreateCategory>(_handleCreateCategory);
    on<_AddAttributeToCategory>(_handleAddAttributeToCategory);
    on<_NameChanged>(_handleNameChanged);
    on<_ParentChanged>(_handleParentChanged);
    on<_AttributeToggled>(_handleAttributeToggled);
    on<_VariantAttr1Changed>(_handleVariantAttr1Changed);
    on<_VariantAttr2Changed>(_handleVariantAttr2Changed);
    on<_SearchAttributes>(_handleSearchAttributes);
    on<_GetAllProducts>(_handleGetAllProducts);
    on<_GetProductsByCategory>(_handleGetProductsByCategory);
    on<_GetProductById>(_handleGetProductById);
    on<_SearchProducts>(_handleSearchProducts);
    on<_CreateProduct>(_handleCreateProduct);
    on<_UpdateProduct>(_handleUpdateProduct);
    on<_UpdateProductAttributes>(_handleUpdateProductAttributes);
    on<_UpdateVariantsBulk>(_handleUpdateVariantsBulk);
    on<_DeleteProduct>(_handleDeleteProduct);
    on<_AddAttributesToProduct>(_handleAddAttributesToProduct);
    on<_CreateFullProduct>(_handleCreateFullProduct);
    on<_SaveTempInfo>(_handleSaveTempInfo);
    on<_SaveTempVariants>(_handleSaveTempVariants);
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
    on<_SaveSelectedAttributes>(_handleSaveSelectedAttributes);
    on<_ActivateProduct>(_handleActivateProduct);
    on<_DeactivateProduct>(_handleDeactivateProduct);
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
          message: "Tạo danh mục thành công",
          categoryId: categoryId,
          parentId: event.parentId));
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

    if (state is ProductDetail) {
      final currentState = state as ProductDetail;
      emit(currentState.copyWith(tempProductInfo: updatedTemp));
    } else {
      emit(CategoryState.initial(
        selectedParentId: event.parentId,
        categories: categories,
        parentCategories: parentCats,
        subCategories: subCats,
        products: state.products ?? [],
        tempProductInfo: updatedTemp,
      ));
    }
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

  FutureOr<void> _handleGetAllProducts(
    _GetAllProducts event,
    Emitter<CategoryState> emit,
  ) async {
    print("_handleGetAllProducts called");

    final oldCategories = state.categories ?? [];
    final oldParentCats = state.parentCategories ?? [];
    final oldSubCats = state.subCategories ?? [];
    final oldTempInfo = state.tempProductInfo;

    final products = await _usecases.getAllProducts();

    emit(CategoryState.loadedCategories(
      categories: oldCategories,
      parentCategories: oldParentCats,
      subCategories: oldSubCats,
      selectedParentId: null,
      selectedChildId: null,
      products: products,
      tempProductInfo: oldTempInfo,
    ));
  }

  FutureOr<void> _handleCreateProduct(
    _CreateProduct event,
    Emitter<CategoryState> emit,
  ) async {
    String? nameError;
    String? priceError;
    String? amountError;
    String? categoryError;
    String? imageError;
    String? discountError;

    if (event.name.trim().isEmpty) {
      nameError = "Tên sản phẩm không được để trống";
    } else if (event.name.trim().length < 3) {
      nameError = "Tên phải có ít nhất 3 ký tự";
    }

    if (event.price == null) {
      priceError = "Giá sản phẩm không được để trống";
    } else if (event.price < 1000) {
      priceError = "Giá tối thiểu là 1,000đ";
    }

    if (event.amount == null || event.amount == 0) {
      amountError = "Số lượng sản phẩm hông được để trống";
    } else if (event.amount < 1) {
      amountError = "Số lượng tối thiểu là 1";
    }

    if (event.discount == null) {
      discountError = "Giảm giá không được để trống";
    } else if (event.discount < 0) {
      discountError = "Giảm giá tối thiểu là 0%";
    } else if (event.discount > 99) {
      discountError = "Giảm giá không được lớn hơn 99%";
    }

    if (event.categoryId == 0) {
      categoryError = "Vui lòng chọn danh mục";
    }

    if (event.image.isEmpty) {
      imageError = "Vui lòng chọn hình ảnh";
    }

    final isValid = nameError == null &&
        priceError == null &&
        amountError == null &&
        categoryError == null &&
        imageError == null &&
        discountError == null;
    if (!isValid) {
      emit(CategoryState.validationError(
        nameError: nameError,
        priceError: priceError,
        amountError: amountError,
        categoryError: categoryError,
        imageError: imageError,
        discountError: discountError,
        tempProductInfo: state.tempProductInfo,
        categories: state.categories ?? [],
        parentCategories: state.parentCategories ?? [],
        subCategories: state.subCategories ?? [],
      ));
      return;
    }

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
      // Thêm attributes nếu có
      if (event.attributes.isNotEmpty) {
        emit(const CategoryState.loading(message: "Đang thêm thuộc tính..."));

        final attributesSuccess = await _usecases.addAttributesToProduct(
          productId: id,
          attributes: event.attributes,
        );

        if (!attributesSuccess) {
          emit(const CategoryState.error(
              message:
                  "Tạo sản phẩm thành công nhưng thêm thuộc tính thất bại"));
          return;
        }
      }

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
    final currentTempInfo = state.tempProductInfo;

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
    final productId = await _usecases.createProduct(
      name: event.name,
      price: event.price,
      amount: 0,
      discount: event.discount,
      description: event.description,
      categoryId: event.categoryId,
      image: imageUrl,
    );

    if (productId == null) {
      emit(const CategoryState.error(message: "Không thể tạo sản phẩm"));
      return;
    }

    if (currentTempInfo?.tempAttributes != null &&
        currentTempInfo!.tempAttributes.isNotEmpty) {
      emit(const CategoryState.loading(message: "Đang thêm thuộc tính..."));

      final attributesSuccess = await _usecases.addAttributesToProduct(
        productId: productId,
        attributes: currentTempInfo.tempAttributes,
      );

      if (!attributesSuccess) {
        emit(const CategoryState.error(
            message: "Tạo sản phẩm thành công nhưng thêm thuộc tính thất bại"));
        return;
      }
    }
    if (currentTempInfo?.tempVariants != null &&
        currentTempInfo!.tempVariants.isNotEmpty) {
      emit(
          const CategoryState.loading(message: "Đang upload ảnh phân loại..."));

      final Map<String, String> uploadedImagesCache = {};
      final variantsWithUploadedImages = <Variant>[];
      int variantIndex = 0;

      for (var variant in currentTempInfo.tempVariants) {
        String? uploadedImageUrl = variant.imageUrl;

        if (variant.imageUrl != null &&
            variant.imageUrl!.isNotEmpty &&
            !variant.imageUrl!.startsWith('http')) {
          if (uploadedImagesCache.containsKey(variant.imageUrl)) {
            uploadedImageUrl = uploadedImagesCache[variant.imageUrl];
          } else {
            final imageFile = File(variant.imageUrl!);
            if (imageFile.existsSync()) {
              final cloudinaryUrl = await _usecases.uploadImage(imageFile);

              if (cloudinaryUrl != null) {
                uploadedImageUrl = cloudinaryUrl;
                uploadedImagesCache[variant.imageUrl!] = cloudinaryUrl;
              } else {}
            }
          }
        }

        String newSku = variant.sku ?? '';
        if (variant.options != null && variant.options!.isNotEmpty) {
          final optionValues = variant.options!
              .map((opt) => '${opt.attributeId}${opt.value}')
              .join('-');
          newSku = '$productId-$optionValues';
        } else {
          newSku = '$productId-variant-$variantIndex';
        }
        variantsWithUploadedImages.add(
          variant.copyWith(
            productId: productId,
            imageUrl: uploadedImageUrl,
            sku: newSku,
          ),
        );

        variantIndex++;
      }

      emit(const CategoryState.loading(message: "Đang tạo phân loại..."));

      final variantsJson =
          variantsWithUploadedImages.map((v) => v.toJson()).toList();

      final variantsSuccess = await _usecases.createVariantsBulk(
        productId: productId,
        variants: variantsJson,
      );

      if (!variantsSuccess) {
        emit(const CategoryState.error(
            message: "Tạo sản phẩm thành công nhưng tạo phân loại thất bại"));
        return;
      }
    }
    emit(const CategoryState.success(
      message: "Tạo sản phẩm thành công!",
      tempProductInfo: null,
    ));
  }

  FutureOr<void> _handleSaveTempVariants(
    _SaveTempVariants event,
    Emitter<CategoryState> emit,
  ) async {
    final currentTempInfo = state.tempProductInfo;

    if (currentTempInfo == null) {
      print('No tempProductInfo found');
      return;
    }

    final updatedTempInfo = currentTempInfo.copyWith(
      tempVariants: event.variants,
    );
    final newState = state.map(
      initial: (s) => s.copyWith(tempProductInfo: updatedTempInfo),
      loading: (s) => s.copyWith(tempProductInfo: updatedTempInfo),
      loadedCategories: (s) => s.copyWith(tempProductInfo: updatedTempInfo),
      loadedProducts: (s) => s.copyWith(tempProductInfo: updatedTempInfo),
      productDetail: (s) => s.copyWith(tempProductInfo: updatedTempInfo),
      success: (s) => s.copyWith(tempProductInfo: updatedTempInfo),
      error: (s) => s.copyWith(tempProductInfo: updatedTempInfo),
      validationError: (s) => s.copyWith(tempProductInfo: updatedTempInfo),
      createdCategory: (s) => state,
      loadedAttributes: (s) => s.copyWith(
        tempProductInfo: updatedTempInfo,
        attributes: s.attributes,
        selectedAttributeIds: s.selectedAttributeIds,
        searchQuery: s.searchQuery,
        tempAttributes: s.tempAttributes,
      ),
    );

    emit(newState);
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

  FutureOr<void> _handleSaveSelectedAttributes(
    _SaveSelectedAttributes event,
    Emitter<CategoryState> emit,
  ) async {
    final currentTemp = state.tempProductInfo ?? const ProductTempInfo();
    final updatedTemp = currentTemp.copyWith(tempAttributes: event.attributes);

    final categories = state.categories ?? [];
    final parentCategories = state.parentCategories ?? [];
    final subCategories = state.subCategories ?? [];
    final products = state.products ?? [];

    emit(CategoryState.loadedCategories(
      categories: categories,
      parentCategories: parentCategories,
      subCategories: subCategories,
      products: products,
      tempProductInfo: updatedTemp,
      selectedParentId: state.selectedParentId,
      selectedChildId: updatedTemp.categoryId,
    ));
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

      final variantsWithImages = <Map<String, dynamic>>[];
      for (final v in event.variants) {
        String? variantImageUrl = v.imageUrl;
        if (variantImageUrl != null && File(variantImageUrl).existsSync()) {
          final uploadedUrl =
              await _usecases.uploadImage(File(variantImageUrl));
          if (uploadedUrl != null) {
            variantImageUrl = uploadedUrl;
            print('Variant image uploaded: $variantImageUrl');
          } else {
            print('Variant image upload failed');
            variantImageUrl = null;
          }
        }

        variantsWithImages.add({
          "sku": v.sku,
          "price": v.price,
          "amount": v.amount,
          "image_url": variantImageUrl,
          "options": v.options
              .map((o) => {
                    "attribute_id": o.attributeId,
                    "value": o.value,
                  })
              .toList(),
        });
      }
      final variantsSuccess = await _usecases.createVariantsBulk(
        productId: id,
        variants: variantsWithImages,
      );

      if (!variantsSuccess) {
        emit(const CategoryState.error(message: "Tạo variants thất bại"));
        return;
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
    final temp = state.tempProductInfo;
    if (temp == null) {
      emit(const CategoryState.error(message: "Thiếu thông tin sản phẩm"));
      return;
    }
    List<Map<String, dynamic>> attrs = [];
    state.maybeWhen(
      loadedAttributes: (attributes,
          selectedIds,
          searchQuery,
          tempInfo,
          tempAttrs,
          categories,
          parentCategories,
          subCategories,
          products,
          selectedAttr1,
          selectedAttr2) {
        if (tempAttrs.isNotEmpty) {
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
        attrs = temp?.tempAttributes ?? [];
      },
    );

    final variants = state.variantTemps;
    if (variants.isNotEmpty) {
      if (variants.any((v) => v.options.isEmpty)) {
        emit(const CategoryState.error(
            message:
                "Vui lòng thêm giá trị cho tất cả các thuộc tính bắt buộc trong biến thể"));
        return;
      }

      if (attrs.isEmpty) {
        final Set<Map<String, dynamic>> uniqueAttrs = {};
        for (final v in variants) {
          for (final o in v.options) {
            uniqueAttrs.add({
              'attribute_id': o.attributeId,
              'name': 'Attribute ${o.attributeId}',
              'value': o.value,
            });
          }
        }
        attrs = uniqueAttrs.toList();
      }

      add(CategoryEvent.createFullProductWithVariants(
        tempInfo: temp,
        attributes: attrs,
        variants: variants,
      ));
    } else {
      if (attrs.isEmpty) {
        emit(const CategoryState.error(
            message: "Vui lòng thêm ít nhất một thuộc tính hoặc biến thể"));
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
    final oldTempInfo = state.tempProductInfo;

    try {
      final products = await _usecases.getProductsByCategory(event.categoryId);

      final isChildCategory = oldSubCats.any((c) => c.id == event.categoryId);

      if (isChildCategory) {
        final childCategory =
            oldSubCats.firstWhere((c) => c.id == event.categoryId);
        emit(CategoryState.loadedCategories(
          categories: oldCategories,
          parentCategories: oldParentCats,
          subCategories: oldSubCats,
          selectedParentId: childCategory.parentId,
          selectedChildId: event.categoryId,
          products: products,
          tempProductInfo: oldTempInfo,
        ));
      } else {
        emit(CategoryState.loadedCategories(
          categories: oldCategories,
          parentCategories: oldParentCats,
          subCategories: oldSubCats,
          selectedParentId: event.categoryId,
          selectedChildId: null,
          products: products,
          tempProductInfo: oldTempInfo,
        ));
      }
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
    final savedTempInfo = state.tempProductInfo;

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

      List<Product> relatedProducts = [];
      if (product.categoryId != null) {
        try {
          final allProducts =
              await _usecases.getProductsByCategory(product.categoryId!);
          relatedProducts =
              allProducts.where((p) => p.id != product.id).take(10).toList();
        } catch (e) {
          print('Error loading related products: $e');
        }
      }

      emit(CategoryState.productDetail(
        product: product,
        specs: specs,
        tempProductInfo: savedTempInfo,
        relatedProducts: relatedProducts,
      ));
    } catch (e) {
      emit(CategoryState.error(message: "Lỗi khi tải sản phẩm: $e"));
    }
  }

  Future<void> _handleSearchProducts(
    _SearchProducts event,
    Emitter<CategoryState> emit,
  ) async {
    final currentTempInfo = state.tempProductInfo;
    final savedCategories = state.categories ?? [];
    final savedParentCategories = state.parentCategories ?? [];
    final savedSubCategories = state.subCategories ?? [];
    final savedSelectedParentId = state.selectedParentId;
    final savedSelectedChildId = state.selectedChildId;

    emit(const CategoryState.loading(message: "Đang tìm kiếm..."));

    try {
      final products = await _usecases.searchProducts(
        query: event.query,
        categoryId: event.categoryId,
      );

      emit(CategoryState.loadedProducts(
        products: products,
        tempProductInfo: currentTempInfo,
        categories: savedCategories,
        parentCategories: savedParentCategories,
        subCategories: savedSubCategories,
        selectedParentId: savedSelectedParentId,
        selectedChildId: savedSelectedChildId,
      ));
    } catch (e) {
      emit(CategoryState.error(
        message: "Lỗi khi tìm kiếm: $e",
        tempProductInfo: currentTempInfo,
      ));
    }
  }

  Future<void> _handleGenerateVariantsAuto(
    _GenerateVariantsAuto event,
    Emitter<CategoryState> emit,
  ) async {
    try {
      final variants = <ProductVariantTemp>[];

      // variant với 1 attr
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
        // variant với 2 attr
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

  FutureOr<void> _handleUpdateProduct(
    _UpdateProduct event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryState.loading(message: "Đang cập nhật sản phẩm..."));

    try {
      String imageUrl = event.image;
      if (imageUrl.isNotEmpty && File(imageUrl).existsSync()) {
        emit(const CategoryState.loading(message: "Đang upload ảnh..."));
        final uploadedUrl = await _usecases.uploadImage(File(imageUrl));
        if (uploadedUrl != null) {
          imageUrl = uploadedUrl;
        } else {
          emit(const CategoryState.error(message: "Upload ảnh thất bại"));
          return;
        }
      }

      final success = await _usecases.updateProduct(
        id: event.id,
        name: event.name,
        price: event.price,
        amount: event.amount,
        discount: event.discount,
        description: event.description,
        categoryId: event.categoryId,
        image: imageUrl,
      );

      if (success) {
        emit(const CategoryState.success(
          message: "Cập nhật sản phẩm thành công!",
        ));
      } else {
        emit(const CategoryState.error(message: "Cập nhật sản phẩm thất bại!"));
      }
    } catch (e) {
      emit(CategoryState.error(message: "Lỗi khi cập nhật sản phẩm: $e"));
    }
  }

  FutureOr<void> _handleUpdateProductAttributes(
    _UpdateProductAttributes event,
    Emitter<CategoryState> emit,
  ) async {
    try {
      final success = await _usecases.updateProductAttributes(
        productId: event.productId,
        attributes: event.attributes,
      );

      if (success) {
        print("Update product attributes success");
      } else {
        print("Update product attributes failed");
      }
    } catch (e) {
      print("Error updating product attributes: $e");
    }
  }

  FutureOr<void> _handleUpdateVariantsBulk(
    _UpdateVariantsBulk event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryState.loading(message: "Đang cập nhật phân loại..."));

    try {
      final success = await _usecases.updateVariantsBulk(
        productId: event.productId,
        variants: event.variants,
      );

      if (success) {
        emit(const CategoryState.success(
          message: "Cập nhật phân loại thành công!",
          products: [],
        ));
      } else {
        emit(
            const CategoryState.error(message: "Cập nhật phân loại thất bại!"));
      }
    } catch (e) {
      emit(CategoryState.error(message: "Lỗi khi cập nhật phân loại: $e"));
    }
  }

  FutureOr<void> _handleDeleteProduct(
    _DeleteProduct event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryState.loading());

    try {
      final success = await _usecases.deleteProduct(event.id);

      if (success) {
        final products = await _usecases.getAllProducts();

        emit(CategoryState.success(
          message: "Xóa sản phẩm thành công!",
          products: products,
        ));
      } else {
        emit(const CategoryState.error(message: "Xóa sản phẩm thất bại!"));
      }
    } catch (e) {
      emit(CategoryState.error(message: "Lỗi khi xóa sản phẩm: $e"));
    }
  }

  FutureOr<void> _handleActivateProduct(
    _ActivateProduct event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryState.loading());

    try {
      final success = await _usecases.updateActiveProduct(
        id: event.id,
        isActive: 1,
      );

      if (success) {
        final products = await _usecases.getAllProducts();

        emit(CategoryState.success(
          message: "Cập nhật sản phẩm thành công!",
          products: products,
        ));
      } else {
        emit(const CategoryState.error(message: "Cập nhật sản phẩm thất bại!"));
      }
    } catch (e) {
      emit(CategoryState.error(message: "Lỗi khi cập nhật sản phẩm: $e"));
    }
  }

  FutureOr<void> _handleDeactivateProduct(
    _DeactivateProduct event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryState.loading());

    try {
      final success = await _usecases.updateActiveProduct(
        id: event.id,
        isActive: 0,
      );

      if (success) {
        final products = await _usecases.getAllProducts();

        emit(CategoryState.success(
          message: "Cập nhật sản phẩm thành công!",
          products: products,
        ));
      } else {
        emit(const CategoryState.error(message: "Cập nhật sản phẩm thất bại!"));
      }
    } catch (e) {
      emit(CategoryState.error(message: "Lỗi khi cập nhật sản phẩm: $e"));
    }
  }
}
