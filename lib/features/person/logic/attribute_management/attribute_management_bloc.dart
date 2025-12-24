import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/models/attribute/attribute_model.dart';
import 'package:tekka_flutter_project/usecases/attribute_usecase.dart';
import 'package:tekka_flutter_project/usecases/category_usecase.dart';

part 'attribute_management_event.dart';
part 'attribute_management_state.dart';
part 'attribute_management_bloc.freezed.dart';

class AttributeManagementBloc
    extends Bloc<AttributeManagementEvent, AttributeManagementState> {
  final CategoryUsecases _categoryUsecases = CategoryUsecases();
  final AttributeUsecase _attributeUsecase = AttributeUsecase();
  AttributeManagementBloc() : super(const AttributeManagementState.initial()) {
    on<_Started>(_handleStarted);
    on<_AddAttribute>(_handleAddAttribute);
    on<_UpdateAttribute>(_handleUpdateAttribute);
    on<_Search>(_handleSearch);
  }

  FutureOr<void> _handleStarted(
    _Started event,
    Emitter<AttributeManagementState> emit,
  ) async {
    try {
      final List<Attribute> attributes =
          await _categoryUsecases.getAllAttributes();
      emit(AttributeManagementState.loaded(attributes: attributes));
    } catch (e) {
      print("Error at _handleStarted: $e");
      emit(const AttributeManagementState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleAddAttribute(
    _AddAttribute event,
    Emitter<AttributeManagementState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(loadedState.copyWith(isLoading: true));
        final Attribute? newAttribute =
            await _attributeUsecase.createAttribute(event.name);
        if (newAttribute != null) {
          final List<Attribute> updatedAttributes = [
            ...loadedState.attributes,
            newAttribute
          ];
          emit(loadedState.copyWith(
            message: "Tạo thuộc tính thành công",
            isLoading: false,
          ));
          emit(loadedState.copyWith(
            attributes: updatedAttributes,
            message: null,
          ));
        } else {
          emit(loadedState.copyWith(
              message: "Đã có lỗi xảy ra, vui lòng thử lại!"));
        }
      }
    } catch (e) {
      print("Error at _handleAddAttribute: $e");
      emit(const AttributeManagementState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleUpdateAttribute(
    _UpdateAttribute event,
    Emitter<AttributeManagementState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(loadedState.copyWith(isLoading: true));
        final Attribute? updatedAttribute =
            await _attributeUsecase.updateAttribute(
          event.id,
          name: event.name,
          isActive: event.isActive,
        );
        if (updatedAttribute != null) {
          final List<Attribute> updatedAttributes =
              loadedState.attributes.map((a) {
            if (a.id == updatedAttribute.id) {
              return updatedAttribute;
            }
            return a;
          }).toList();
          emit(loadedState.copyWith(
            message: "Cập nhật thuộc tính thành công",
            isLoading: false,
          ));
          emit(loadedState.copyWith(
            attributes: updatedAttributes,
            message: null,
          ));
        }
      }
    } catch (e) {
      print("Error at _handleUpdateAttribute: $e");
      emit(const AttributeManagementState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleSearch(
    _Search event,
    Emitter<AttributeManagementState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(loadedState.copyWith(isLoading: true));
        final List<Attribute> attributes =
          await _categoryUsecases.getAllAttributes(search: event.query);
        emit(loadedState.copyWith(
          attributes: attributes,
          isLoading: false,
        ));
      }
    } catch (e) {
      print("Error at _handleSearch: $e");
      emit(const AttributeManagementState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }
}
