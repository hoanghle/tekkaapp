import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../models/product/attribute_value_input.dart';
import '../../../../models/variant_option/variant_option_model.dart';
import '../../../../models/variants/variant_model.dart';
import '../../../../usecases/category_usecase.dart';

part 'variant_event.dart';
part 'variant_state.dart';
part 'variant_bloc.freezed.dart';


class VariantBloc extends Bloc<VariantEvent, VariantState> {
  final CategoryUsecases _usecases = CategoryUsecases();

  VariantBloc() : super(const VariantState.initial()) {
    on<_SelectAttribute>(_onSelectAttribute);
    on<_AddAttributeValue>(_onAddAttributeValue);
    on<_UpdateAttributeValueText>(_onUpdateAttributeValueText);
    on<_UpdateAttributeValueImage>(_onUpdateAttributeValueImage);
    on<_RemoveAttributeValue>(_onRemoveAttributeValue);
    on<_GenerateVariants>(_onGenerateVariants);
    on<_UpdateVariantPrice>(_onUpdateVariantPrice);
    on<_UpdateVariantAmount>(_onUpdateVariantAmount);
    on<_SubmitVariants>(_onSubmitVariants);
    on<_ResetVariantState>(_onResetVariantState);

    on<_RestoreTempVariants>(_onRestoreTempVariants);
    on<_LoadExistingVariants>(_onLoadExistingVariants);
    on<_UpdateExistingVariantPrice>(_onUpdateExistingVariantPrice);
    on<_UpdateExistingVariantAmount>(_onUpdateExistingVariantAmount);
    on<_UpdateExistingVariantOption>(_onUpdateExistingVariantOption);
    on<_UpdateExistingVariantImage>(_onUpdateExistingVariantImage);
    on<_SaveExistingVariants>(_onSaveExistingVariants);
  }

  Future<void> _onSelectAttribute(
      _SelectAttribute event,
      Emitter<VariantState> emit,
      ) async {
    if (state is VariantInitial) {
      final newSlots = {event.slot: event.attributeId};
      final newNames = {event.slot: event.attributeName};
      final newInputs = {event.attributeId: <AttributeValueInput>[]};

      emit(VariantState.loaded(
        attributeInputs: newInputs,
        attributeSlots: newSlots,
        attributeNames: newNames,
      ));
      return;
    }

    if (state is! VariantLoaded) return;

    final currentState = state as VariantLoaded;
    final newSlots = Map<int, int>.from(currentState.attributeSlots);
    final newNames = Map<int, String>.from(currentState.attributeNames);
    final newInputs = Map<int, List<AttributeValueInput>>.from(currentState.attributeInputs);

    newSlots[event.slot] = event.attributeId;
    newNames[event.slot] = event.attributeName;

    if (!newInputs.containsKey(event.attributeId)) {
      newInputs[event.attributeId] = [];
    }

    emit(VariantState.loaded(
      attributeInputs: newInputs,
      attributeSlots: newSlots,
      attributeNames: newNames,
      generatedVariants: currentState.generatedVariants,
    ));
  }
  Future<void> _onAddAttributeValue(
      _AddAttributeValue event,
      Emitter<VariantState> emit,
      ) async {
    if (state is! VariantLoaded) return;

    final currentState = state as VariantLoaded;
    print('_onAddAttributeValue: current generatedVariants count = ${currentState.generatedVariants.length}');
    final newInputs = Map<int, List<AttributeValueInput>>.from(currentState.attributeInputs);

    if (newInputs.containsKey(event.attributeId)) {
      newInputs[event.attributeId] = [
        ...newInputs[event.attributeId]!,
        AttributeValueInput(),
      ];
    }

    emit(VariantState.loaded(
      attributeInputs: newInputs,
      attributeSlots: currentState.attributeSlots,
      attributeNames: currentState.attributeNames,
      generatedVariants: currentState.generatedVariants,
    ));
    print('_onAddAttributeValue: after emit generatedVariants count = ${currentState.generatedVariants.length}');
  }


  Future<void> _onUpdateAttributeValueText(
      _UpdateAttributeValueText event,
      Emitter<VariantState> emit,
      ) async {
    if (state is! VariantLoaded) return;

    final currentState = state as VariantLoaded;
    final newInputs = Map<int, List<AttributeValueInput>>.from(currentState.attributeInputs);

    if (newInputs.containsKey(event.attributeId) &&
        event.valueIndex < newInputs[event.attributeId]!.length) {
      final values = List<AttributeValueInput>.from(newInputs[event.attributeId]!);
      values[event.valueIndex] = values[event.valueIndex].copyWith(text: event.text);
      newInputs[event.attributeId] = values;
    }

    emit(VariantState.loaded(
      attributeInputs: newInputs,
      attributeSlots: currentState.attributeSlots,
      attributeNames: currentState.attributeNames,
      generatedVariants: currentState.generatedVariants,
    ));
  }

  Future<void> _onUpdateAttributeValueImage(
      _UpdateAttributeValueImage event,
      Emitter<VariantState> emit,
      ) async {
    if (state is! VariantLoaded) return;

    final currentState = state as VariantLoaded;
    final newInputs = Map<int, List<AttributeValueInput>>.from(currentState.attributeInputs);

    if (newInputs.containsKey(event.attributeId) &&
        event.valueIndex < newInputs[event.attributeId]!.length) {
      final values = List<AttributeValueInput>.from(newInputs[event.attributeId]!);
      values[event.valueIndex] = values[event.valueIndex].copyWith(image: event.image);
      newInputs[event.attributeId] = values;
    }

    emit(VariantState.loaded(
      attributeInputs: newInputs,
      attributeSlots: currentState.attributeSlots,
      attributeNames: currentState.attributeNames,
      generatedVariants: currentState.generatedVariants,
    ));
  }
  Future<void> _onRemoveAttributeValue(
      _RemoveAttributeValue event,
      Emitter<VariantState> emit,
      ) async {
    if (state is! VariantLoaded) return;

    final currentState = state as VariantLoaded;
    final newInputs = Map<int, List<AttributeValueInput>>.from(currentState.attributeInputs);

    if (newInputs.containsKey(event.attributeId) &&
        event.valueIndex < newInputs[event.attributeId]!.length) {
      final values = List<AttributeValueInput>.from(newInputs[event.attributeId]!);
      values.removeAt(event.valueIndex);
      newInputs[event.attributeId] = values;
    }

    emit(VariantState.loaded(
      attributeInputs: newInputs,
      attributeSlots: currentState.attributeSlots,
      attributeNames: currentState.attributeNames,
      generatedVariants: currentState.generatedVariants,
    ));
  }
  Future<void> _onGenerateVariants(
      _GenerateVariants event,
      Emitter<VariantState> emit,
      ) async {
    if (state is! VariantLoaded) return;

    final currentState = state as VariantLoaded;
    final attributeInputs = currentState.attributeInputs;
    final attributeSlots = currentState.attributeSlots;
    final attributeNames = currentState.attributeNames;
    final generatedVariants = currentState.generatedVariants;

    if (attributeSlots.isEmpty) {
      emit(VariantState.loaded(
        attributeInputs: attributeInputs,
        attributeSlots: attributeSlots,
        attributeNames: attributeNames,
        generatedVariants: generatedVariants,
        errorMessage: 'Vui lòng chọn ít nhất 1 thuộc tính',
      ));
      return;
    }

    for (var attrId in attributeSlots.values) {
      if (!attributeInputs.containsKey(attrId) ||
          attributeInputs[attrId]!.isEmpty ||
          attributeInputs[attrId]!.any((v) => v.text.trim().isEmpty)) {
        emit(VariantState.loaded(
          attributeInputs: attributeInputs,
          attributeSlots: attributeSlots,
          attributeNames: attributeNames,
          generatedVariants: generatedVariants,
          errorMessage: 'Vui lòng nhập giá trị cho tất cả thuộc tính',
        ));
        return;
      }
    }

    final newVariants = _generateVariantCombinations(
      attributeInputs: attributeInputs,
      attributeSlots: attributeSlots,
      productId: event.productId,
    );

    print('=== GENERATE VARIANTS DEBUG ===');
    print('Existing variants count: ${generatedVariants.length}');
    for (var v in generatedVariants) {
      print('  Existing: ${v.options?.map((o) => '${o.attributeId}:${o.value}').join(", ")} - price: ${v.price}, amount: ${v.amount}');
    }
    print('New variants count: ${newVariants.length}');
    for (var v in newVariants) {
      print('  New: ${v.options?.map((o) => '${o.attributeId}:${o.value}').join(", ")} - price: ${v.price}, amount: ${v.amount}');
    }

    // Merge with existing variants - preserve price/amount if variant already exists
    final mergedVariants = <Variant>[];
    for (var newVariant in newVariants) {
      // Check if this variant combination already exists (order-independent)
      Variant? matchedExisting;
      for (var existing in generatedVariants) {
        if (existing.options == null || newVariant.options == null) continue;
        if (existing.options!.length != newVariant.options!.length) continue;
        
        // Create sets of "attributeId:value" for comparison (order-independent)
        final existingSet = existing.options!
            .map((opt) => '${opt.attributeId}:${opt.value}')
            .toSet();
        final newSet = newVariant.options!
            .map((opt) => '${opt.attributeId}:${opt.value}')
            .toSet();
        
        // Check if sets are equal (same attributeId:value pairs regardless of order)
        if (existingSet.length == newSet.length && 
            existingSet.difference(newSet).isEmpty) {
          matchedExisting = existing;
          print('  → Matched existing variant: ${existing.options?.map((o) => '${o.attributeId}:${o.value}').join(", ")}');
          break;
        }
      }
      
      // If found existing variant with same options, preserve its price/amount
      if (matchedExisting != null) {
        final preserved = newVariant.copyWith(
          price: matchedExisting.price,
          amount: matchedExisting.amount,
          imageUrl: matchedExisting.imageUrl ?? newVariant.imageUrl,
        );
        mergedVariants.add(preserved);
        print('✓ Preserved: ${preserved.options?.map((o) => o.value).join("-")} - ${preserved.price}đ, ${preserved.amount} items');
      } else {
        mergedVariants.add(newVariant);
        print('✓ New variant: ${newVariant.options?.map((o) => o.value).join("-")} - ${newVariant.price}đ, ${newVariant.amount} items');
      }
    }

    for (var i = 0; i < mergedVariants.length; i++) {
      final v = mergedVariants[i];
      print('Variant ${i + 1}: ${v.options?.map((o) => o.value).join(" - ")} - ${v.price}đ - ${v.amount} items');
    }

    emit(VariantState.loaded(
      attributeInputs: attributeInputs,
      attributeSlots: attributeSlots,
      attributeNames: attributeNames,
      generatedVariants: mergedVariants,
    ));
  }

  List<Variant> _generateVariantCombinations({
    required Map<int, List<AttributeValueInput>> attributeInputs,
    required Map<int, int> attributeSlots,
    required int productId,
  }) {
    final sortedSlots = attributeSlots.keys.toList()..sort();

    if (sortedSlots.length == 1) {
      return _generateSingleAttributeVariants(
        attributeInputs: attributeInputs,
        attributeSlots: attributeSlots,
        productId: productId,
        sortedSlots: sortedSlots,
      );
    } else if (sortedSlots.length == 2) {
      return _generateTwoAttributeVariants(
        attributeInputs: attributeInputs,
        attributeSlots: attributeSlots,
        productId: productId,
      );
    }

    return [];
  }

  List<Variant> _generateSingleAttributeVariants({
    required Map<int, List<AttributeValueInput>> attributeInputs,
    required Map<int, int> attributeSlots,
    required int productId,
    required List<int> sortedSlots,
  }) {
    final attrId = attributeSlots[sortedSlots[0]]!;
    final values = attributeInputs[attrId]!;

    return values.map((value) {
      return Variant(
        sku: "",
        productId: productId,
        price: 0,
        amount: 0,
        imageUrl: value.image?.path,
        options: [
          VariantOption(attributeId: attrId, value: value.text),
        ],
      );
    }).toList();
  }

  List<Variant> _generateTwoAttributeVariants({
    required Map<int, List<AttributeValueInput>> attributeInputs,
    required Map<int, int> attributeSlots,
    required int productId,
  }) {
    final attr1Id = attributeSlots[1]!;
    final attr2Id = attributeSlots[2]!;
    final values1 = attributeInputs[attr1Id]!;
    final values2 = attributeInputs[attr2Id]!;

    return values1.expand((val1) {
      return values2.map((val2) {
        return Variant(
          sku: "",
          productId: productId,
          price: 0,
          amount: 0,
          imageUrl: val1.image?.path,
          options: [
            VariantOption(attributeId: attr1Id, value: val1.text),
            VariantOption(attributeId: attr2Id, value: val2.text),
          ],
        );
      });
    }).toList();
  }

  Future<void> _onUpdateVariantPrice(
      _UpdateVariantPrice event,
      Emitter<VariantState> emit,
      ) async {
    if (state is! VariantLoaded) return;

    final currentState = state as VariantLoaded;
    if (event.variantIndex >= currentState.generatedVariants.length) return;

    final newVariants = List<Variant>.from(currentState.generatedVariants);
    newVariants[event.variantIndex] = newVariants[event.variantIndex].copyWith(
      price: event.price,
    );

    emit(VariantState.loaded(
      attributeInputs: currentState.attributeInputs,
      attributeSlots: currentState.attributeSlots,
      attributeNames: currentState.attributeNames,
      generatedVariants: newVariants,
    ));
  }

  Future<void> _onUpdateVariantAmount(
      _UpdateVariantAmount event,
      Emitter<VariantState> emit,
      ) async {
    if (state is! VariantLoaded) return;

    final currentState = state as VariantLoaded;
    if (event.variantIndex >= currentState.generatedVariants.length) return;

    final newVariants = List<Variant>.from(currentState.generatedVariants);
    newVariants[event.variantIndex] = newVariants[event.variantIndex].copyWith(
      amount: event.amount,
    );

    emit(VariantState.loaded(
      attributeInputs: currentState.attributeInputs,
      attributeSlots: currentState.attributeSlots,
      attributeNames: currentState.attributeNames,
      generatedVariants: newVariants,
    ));
  }

  Future<void> _onSubmitVariants(
      _SubmitVariants event,
      Emitter<VariantState> emit,
      ) async {
    if (state is! VariantLoaded) return;

    final currentState = state as VariantLoaded;
    final attributeInputs = currentState.attributeInputs;
    final attributeSlots = currentState.attributeSlots;
    final attributeNames = currentState.attributeNames;
    final generatedVariants = currentState.generatedVariants;

    final hasInvalidVariant = generatedVariants.any(
          (v) => (v.price ?? 0) <= 0 || (v.amount ?? 0) <= 0,
    );

    if (hasInvalidVariant) {
      emit(VariantState.loaded(
        attributeInputs: attributeInputs,
        attributeSlots: attributeSlots,
        attributeNames: attributeNames,
        generatedVariants: generatedVariants,
        errorMessage: 'Vui lòng nhập giá và số lượng cho tất cả phân loại',
      ));
      return;
    }

    emit(VariantState.loading(
      attributeInputs: attributeInputs,
      attributeSlots: attributeSlots,
      attributeNames: attributeNames,
      generatedVariants: generatedVariants,
    ));

    for (var i = 0; i < generatedVariants.length; i++) {
      final v = generatedVariants[i];
      print(
        'Variant ${i + 1}: ${v.options?.map((o) => o.value).join(" - ")} - ${v.price}đ - ${v.amount} items',
      );
    }

    emit(VariantState.success(
      attributeInputs: attributeInputs,
      attributeSlots: attributeSlots,
      attributeNames: attributeNames,
      generatedVariants: generatedVariants,
      message: 'Đã tạo ${generatedVariants.length} phân loại!',
    ));
  }

  Future<void> _onResetVariantState(
      _ResetVariantState event,
      Emitter<VariantState> emit,
      ) async {
    emit(const VariantState.initial());
  }

  Future<void> _onRestoreTempVariants(
      _RestoreTempVariants event,
      Emitter<VariantState> emit,
      ) async {
    try {
      print('_onRestoreTempVariants: restoring ${event.tempVariants.length} variants');
      
      // Extract attribute info from tempAttributes
      final Map<int, int> attributeSlots = {};
      final Map<int, String> attributeNames = {};
      final Map<int, List<AttributeValueInput>> attributeInputs = {};
      
      // Build attribute slots and names from tempAttributes
      if (event.tempAttributes.isNotEmpty) {
        int slot = 1;
        for (var attr in event.tempAttributes) {
          final attrId = attr['attribute_id'] as int;
          final attrName = attr['name'] as String;
          attributeSlots[slot] = attrId;
          attributeNames[slot] = attrName;
          slot++;
          if (slot > 2) break; // Only support 2 attributes
        }
      }
      
      // Extract unique values for each attribute from tempVariants
      for (var variant in event.tempVariants) {
        if (variant.options != null) {
          for (var option in variant.options!) {
            final attrId = option.attributeId;
            final value = option.value;
            
            if (!attributeInputs.containsKey(attrId)) {
              attributeInputs[attrId] = [];
            }
            
            // Check if this value already exists
            final existingValues = attributeInputs[attrId]!;
            final valueExists = existingValues.any((input) => input.text == value);
            
            if (!valueExists) {
              attributeInputs[attrId]!.add(AttributeValueInput(
                text: value,
                image: variant.imageUrl != null && variant.imageUrl!.isNotEmpty 
                    ? File(variant.imageUrl!) 
                    : null,
              ));
            }
          }
        }
      }
      
      print('Restored attributeSlots: $attributeSlots');
      print('Restored attributeNames: $attributeNames');
      print('Restored attributeInputs keys: ${attributeInputs.keys}');
      
      // Cast tempVariants to List<Variant>
      final List<Variant> variants = event.tempVariants.cast<Variant>();
      print('About to emit VariantState.loaded with ${variants.length} generatedVariants');
      for (var v in variants) {
        print('  Variant: ${v.options?.map((o) => o.value).join("-")} - ${v.price}đ, ${v.amount} items');
      }
      
      emit(VariantState.loaded(
        attributeInputs: attributeInputs,
        attributeSlots: attributeSlots,
        attributeNames: attributeNames,
        generatedVariants: variants,
      ));
      
      print('After emit, checking state...');
      if (state is VariantLoaded) {
        final loadedState = state as VariantLoaded;
        print('State is VariantLoaded with ${loadedState.generatedVariants.length} variants');
      } else {
        print('State is NOT VariantLoaded, it is: ${state.runtimeType}');
      }
    } catch (e) {
      print('Error in _onRestoreTempVariants: $e');
      emit(const VariantState.initial());
    }
  }

  Future<void> _onLoadExistingVariants(
      _LoadExistingVariants event,
      Emitter<VariantState> emit,
      ) async {
    emit(VariantState.editLoaded(variants: event.variants));
  }

  Future<void> _onUpdateExistingVariantPrice(
      _UpdateExistingVariantPrice event,
      Emitter<VariantState> emit,
      ) async {
    if (state is! VariantEditLoaded) return;

    final currentState = state as VariantEditLoaded;
    final updatedVariants = currentState.variants.map((v) {
      if (v.id == event.variantId) {
        return v.copyWith(price: event.price);
      }
      return v;
    }).toList();

    emit(VariantState.editLoaded(variants: updatedVariants));
  }

  Future<void> _onUpdateExistingVariantAmount(
      _UpdateExistingVariantAmount event,
      Emitter<VariantState> emit,
      ) async {
    if (state is! VariantEditLoaded) return;

    final currentState = state as VariantEditLoaded;
    final updatedVariants = currentState.variants.map((v) {
      if (v.id == event.variantId) {
        return v.copyWith(amount: event.amount);
      }
      return v;
    }).toList();

    emit(VariantState.editLoaded(variants: updatedVariants));
  }

  Future<void> _onUpdateExistingVariantOption(
      _UpdateExistingVariantOption event,
      Emitter<VariantState> emit,
      ) async {
    if (state is! VariantEditLoaded) return;

    final currentState = state as VariantEditLoaded;
    final updatedVariants = currentState.variants.map((v) {
      if (v.id == event.variantId) {
        final updatedOptions = List<VariantOption>.from(v.options ?? []);
        if (event.optionIndex < updatedOptions.length) {
          updatedOptions[event.optionIndex] = updatedOptions[event.optionIndex].copyWith(
            value: event.value,
          );
        }
        return v.copyWith(options: updatedOptions);
      }
      return v;
    }).toList();

    emit(VariantState.editLoaded(variants: updatedVariants));
  }

  Future<void> _onUpdateExistingVariantImage(
      _UpdateExistingVariantImage event,
      Emitter<VariantState> emit,
      ) async {
    if (state is! VariantEditLoaded) return;

    final currentState = state as VariantEditLoaded;
    final updatedVariants = currentState.variants.map((v) {
      if (v.id == event.variantId) {
        return v.copyWith(imageUrl: event.image?.path);
      }
      return v;
    }).toList();

    emit(VariantState.editLoaded(variants: updatedVariants));
  }

  Future<void> _onSaveExistingVariants(
      _SaveExistingVariants event,
      Emitter<VariantState> emit,
      ) async {
    if (state is! VariantEditLoaded) return;

    final currentState = state as VariantEditLoaded;
    final variants = currentState.variants;

    final hasInvalidVariant = variants.any(
          (v) => (v.price ?? 0) <= 0 || (v.amount ?? 0) <= 0,
    );

    if (hasInvalidVariant) {
      emit(VariantState.editLoaded(
        variants: variants,
        errorMessage: 'Vui lòng nhập giá và số lượng hợp lệ cho tất cả phân loại',
      ));
      return;
    }

    emit(VariantState.editSaving(variants: variants));

    try {
      final variantsData = variants.map((v) {
        return {
          "id": v.id,
          "sku": v.sku,
          "price": v.price,
          "amount": v.amount,
          "image_url": v.imageUrl,
          "options": (v.options ?? []).map((opt) {
            return {
              "attribute_id": opt.attributeId,
              "value": opt.value,
            };
          }).toList(),
        };
      }).toList();

      final success = await _usecases.updateVariantsBulk(
        productId: event.productId,
        variants: variantsData,
      );

      if (success) {
        emit(VariantState.success(
          generatedVariants: variants,
          message: 'Đã cập nhật ${variants.length} phân loại!',
        ));
      } else {
        emit(VariantState.editLoaded(
          variants: variants,
          errorMessage: 'Cập nhật thất bại. Vui lòng thử lại.',
        ));
      }
    } catch (e) {
      emit(VariantState.editLoaded(
        variants: variants,
        errorMessage: 'Lỗi khi cập nhật: ${e.toString()}',
      ));
    }
  }
}

