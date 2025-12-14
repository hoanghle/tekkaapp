import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/models/ai_agent/product_compare_response.dart';
import 'package:tekka_flutter_project/models/category/category_model.dart';
import 'package:tekka_flutter_project/models/product/product_model.dart';
import 'package:tekka_flutter_project/usecases/ai_agent_usecase.dart';
import 'package:tekka_flutter_project/usecases/category_usecase.dart';

part 'ai_compare_event.dart';
part 'ai_compare_state.dart';
part 'ai_compare_bloc.freezed.dart';

class AiCompareBloc extends Bloc<AiCompareEvent, AiCompareState> {
  final CategoryUsecases _categoryUsecases = CategoryUsecases();
  final AIAgentUsecase _aiAgentUsecase = AIAgentUsecase();

  AiCompareBloc() : super(const AiCompareState.initial()) {
    on<_Started>(_handleStarted);
    on<_SelectCategory>(_handleSelectCategory);
    on<_SelectSubCategory>(_handleSelectSubCategory);
    on<_SelectProducts>(_handleSelectProducts);
    on<_Compare>(_handleCompare);
  }

  FutureOr<void> _handleStarted(
    _Started event,
    Emitter<AiCompareState> emit,
  ) async {
    try {
      final List<Category> subCategories =
          await _categoryUsecases.getSubCategories(event.categoryId);
      if (subCategories.isEmpty) {
        final List<Product> products =
            await _categoryUsecases.getProductsByCategory(event.categoryId);
        emit(AiCompareState.loaded(products: products));
      } else {
        emit(AiCompareState.loaded(subCategories: subCategories));
        final loadedState = state as Loaded;
        final List<Product> products = await _categoryUsecases
            .getProductsByCategory(subCategories.first.id);
        emit(loadedState.copyWith(products: products));
      }
    } catch (e) {
      print("Error at _handleStarted : $e");
      Exception("Erorr at _handleStarted : $e");
      emit(const AiCompareState.error("Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleSelectCategory(
    _SelectCategory event,
    Emitter<AiCompareState> emit,
  ) async {
    try {
      final List<Category> subCategories =
          await _categoryUsecases.getSubCategories(event.categoryId);
      if (subCategories.isEmpty) {
        final List<Product> products =
            await _categoryUsecases.getProductsByCategory(event.categoryId);
        emit(AiCompareState.loaded(products: products));
      } else {
        final List<Product> products = await _categoryUsecases
            .getProductsByCategory(subCategories.first.id);
        emit(AiCompareState.loaded(
          subCategories: subCategories,
          products: products,
          selectedProducts: [],
        ));
      }
    } catch (e) {
      print("Error at _handleSelectCategory: $e");
      Exception("Error at _handleSelectCategory: $e");
      emit(const AiCompareState.error("Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleSelectSubCategory(
    _SelectSubCategory event,
    Emitter<AiCompareState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(
          loadedState.copyWith(
            products: [],
            selectedProducts: [],
          ),
        );
        final List<Product> products =
            await _categoryUsecases.getProductsByCategory(event.subCategoryId);
        emit(loadedState.copyWith(products: products, selectedProducts: []));
      }
    } catch (e) {
      print("Error at _handleSelectSubCategory: $e");
      Exception("Error at _handleSelectSubCategory: $e");
      emit(const AiCompareState.error("Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleSelectProducts(
    _SelectProducts event,
    Emitter<AiCompareState> emit,
  ) async {
    if (state is Loaded) {
      final loadedState = state as Loaded;
      emit(loadedState.copyWith(
          selectedProducts: List<Product>.from(event.products)));
    }
  }

  FutureOr<void> _handleCompare(
    _Compare event,
    Emitter<AiCompareState> emit,
  ) async {
    if (state is Loaded) {
      final loadedState = state as Loaded;
      emit(loadedState.copyWith(isComparing: true));
      final List<int> productIds = event.products.map((e) => e.id).toList();
      final List<String> productNames =
          event.products.map((e) => e.name).toList();
      final List<ProductCompareResponse> productResponse =
          await _categoryUsecases.getAttributesOfProducts(productIds);
      final String aiMessage = await _aiAgentUsecase.compareProducts(
        productNames,
        event.aiInstruction,
      );
      emit(loadedState.copyWith(
        productCompareResponses: productResponse,
        aiMessage: aiMessage,
        isComparing: false,
        isCompareSuccess: true,
      ));
      emit(loadedState.copyWith(
        productCompareResponses: productResponse,
        aiMessage: aiMessage,
        isCompareSuccess: false,
      ));
    }
  }
}
