import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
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
    on<_UpdateVariantImage>(_onUpdateVariantImage);
    on<_SubmitVariants>(_onSubmitVariants);
    on<_ResetVariantState>(_onResetVariantState);

    on<_RestoreTempVariants>(_onRestoreTempVariants);
    on<_LoadExistingVariants>(_onLoadExistingVariants);
    on<_UpdateExistingVariantPrice>(_onUpdateExistingVariantPrice);
    on<_UpdateExistingVariantAmount>(_onUpdateExistingVariantAmount);
    on<_UpdateExistingVariantOption>(_onUpdateExistingVariantOption);
    on<_UpdateExistingVariantImage>(_onUpdateExistingVariantImage);
    on<_SaveExistingVariants>(_onSaveExistingVariants);
    on<_ToggleVariantList>(_onToggleVariantList);
  }

  Future<void> _onToggleVariantList(
      _ToggleVariantList event,
      Emitter<VariantState> emit,
      ) async {
    if (state is! VariantLoaded) return;

    final currentState = state as VariantLoaded;
    emit(VariantState.loaded(
      attributeInputs: currentState.attributeInputs,
      attributeSlots: currentState.attributeSlots,
      attributeNames: currentState.attributeNames,
      generatedVariants: currentState.generatedVariants,
      errorMessage: currentState.errorMessage,
      showVariantList: event.show,
    ));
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
      showVariantList: currentState.showVariantList,
    ));
  }


  Future<void> _onUpdateAttributeValueText(
      _UpdateAttributeValueText event,
      Emitter<VariantState> emit,
      ) async {
    if (state is! VariantLoaded) return;

    final currentState = state as VariantLoaded;
    final newInputs = Map<int, List<AttributeValueInput>>.from(currentState.attributeInputs);

    String? oldValue;
    if (newInputs.containsKey(event.attributeId) &&
        event.valueIndex < newInputs[event.attributeId]!.length) {
      oldValue = newInputs[event.attributeId]![event.valueIndex].text;
      final values = List<AttributeValueInput>.from(newInputs[event.attributeId]!);
      values[event.valueIndex] = values[event.valueIndex].copyWith(text: event.text);
      newInputs[event.attributeId] = values;
    }

    List<Variant> updatedVariants;
    
    // Check if any existing variants have the oldValue
    final hasVariantsWithOldValue = currentState.generatedVariants.any((variant) =>
        variant.options?.any((option) =>
            option.attributeId == event.attributeId && option.value == oldValue) ?? false);
    
    // If oldValue is empty AND no variants have this oldValue, this is a new value -> generate new variants
    if ((oldValue == null || oldValue.isEmpty) && !hasVariantsWithOldValue && event.text.isNotEmpty) {
      updatedVariants = List<Variant>.from(currentState.generatedVariants);
      
      // Generate new variants for this new value
      final newVariants = _generateVariantsForNewValue(
        attributeId: event.attributeId,
        newValue: event.text,
        attributeInputs: newInputs,
        attributeSlots: currentState.attributeSlots,
        productId: currentState.generatedVariants.firstOrNull?.productId ?? 0,
      );
      
      updatedVariants.addAll(newVariants);
    } else {
      // Update existing variants with the new value
      updatedVariants = currentState.generatedVariants.map((variant) {
        if (variant.options == null) return variant;
        
        final updatedOptions = variant.options!.map((option) {
          if (option.attributeId == event.attributeId && option.value == oldValue) {
            return option.copyWith(value: event.text);
          }
          return option;
        }).toList();
        
        return variant.copyWith(options: updatedOptions);
      }).toList();
    }

    emit(VariantState.loaded(
      attributeInputs: newInputs,
      attributeSlots: currentState.attributeSlots,
      attributeNames: currentState.attributeNames,
      generatedVariants: updatedVariants,
      showVariantList: currentState.showVariantList,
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

    String? removedValue;
    if (newInputs.containsKey(event.attributeId) &&
        event.valueIndex < newInputs[event.attributeId]!.length) {
      final values = List<AttributeValueInput>.from(newInputs[event.attributeId]!);
      removedValue = values[event.valueIndex].text;
      values.removeAt(event.valueIndex);
      newInputs[event.attributeId] = values;
    }

    // Remove variants that have the removed value
    final updatedVariants = currentState.generatedVariants.where((variant) {
      if (variant.options == null) return true;
      
      // Check if this variant has the removed value
      final hasRemovedValue = variant.options!.any((option) =>
          option.attributeId == event.attributeId && option.value == removedValue);
      
      // Keep variant only if it doesn't have the removed value
      return !hasRemovedValue;
    }).toList();

    emit(VariantState.loaded(
      attributeInputs: newInputs,
      attributeSlots: currentState.attributeSlots,
      attributeNames: currentState.attributeNames,
      generatedVariants: updatedVariants,
      showVariantList: currentState.showVariantList,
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

    final mergedVariants = <Variant>[];
    for (var newVariant in newVariants) {
      Variant? matchedExisting;
      for (var existing in generatedVariants) {
        if (existing.options == null || newVariant.options == null) continue;
        if (existing.options!.length != newVariant.options!.length) continue;
        
        final existingSet = existing.options!
            .map((opt) => '${opt.attributeId}:${opt.value}')
            .toSet();
        final newSet = newVariant.options!
            .map((opt) => '${opt.attributeId}:${opt.value}')
            .toSet();
        
        if (existingSet.length == newSet.length &&
            existingSet.difference(newSet).isEmpty) {
          matchedExisting = existing;
          break;
        }
      }
      
      if (matchedExisting != null) {
        final preserved = newVariant.copyWith(
          id: matchedExisting.id, // Preserve id to UPDATE instead of CREATE
          price: matchedExisting.price,
          amount: matchedExisting.amount,
          imageUrl: matchedExisting.imageUrl ?? newVariant.imageUrl,
        );
        mergedVariants.add(preserved);
      } else {
        mergedVariants.add(newVariant);
      }
    }

    for (var i = 0; i < mergedVariants.length; i++) {
      final v = mergedVariants[i];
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

  List<Variant> _generateVariantsForNewValue({
    required int attributeId,
    required String newValue,
    required Map<int, List<AttributeValueInput>> attributeInputs,
    required Map<int, int> attributeSlots,
    required int productId,
  }) {
    // Find which slot this attribute is in
    int? targetSlot;
    for (var entry in attributeSlots.entries) {
      if (entry.value == attributeId) {
        targetSlot = entry.key;
        break;
      }
    }
    
    if (targetSlot == null) return [];
    
    // Get the other slot
    final otherSlot = targetSlot == 1 ? 2 : 1;
    final otherAttrId = attributeSlots[otherSlot];
    
    // If no other attribute, create single variant
    if (otherAttrId == null) {
      return [
        Variant(
          sku: "",
          productId: productId,
          price: 0,
          amount: 0,
          options: [
            VariantOption(attributeId: attributeId, value: newValue),
          ],
        ),
      ];
    }
    
    // Generate combinations with other attribute values
    final otherValues = attributeInputs[otherAttrId] ?? [];
    
    return otherValues.map((otherValue) {
      final options = targetSlot == 1
          ? [
              VariantOption(attributeId: attributeId, value: newValue),
              VariantOption(attributeId: otherAttrId, value: otherValue.text),
            ]
          : [
              VariantOption(attributeId: otherAttrId, value: otherValue.text),
              VariantOption(attributeId: attributeId, value: newValue),
            ];
      
      return Variant(
        sku: "",
        productId: productId,
        price: 0,
        amount: 0,
        options: options,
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
      showVariantList: currentState.showVariantList,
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
      showVariantList: currentState.showVariantList,
    ));
  }

  Future<void> _onUpdateVariantImage(
      _UpdateVariantImage event,
      Emitter<VariantState> emit,
      ) async {
    if (state is! VariantLoaded) return;

    final currentState = state as VariantLoaded;
    if (event.variantIndex >= currentState.generatedVariants.length) return;

    final newVariants = List<Variant>.from(currentState.generatedVariants);
    newVariants[event.variantIndex] = newVariants[event.variantIndex].copyWith(
      imageUrl: event.image?.path,
    );

    emit(VariantState.loaded(
      attributeInputs: currentState.attributeInputs,
      attributeSlots: currentState.attributeSlots,
      attributeNames: currentState.attributeNames,
      generatedVariants: newVariants,
      showVariantList: currentState.showVariantList,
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
      final Map<int, int> attributeSlots = {};
      final Map<int, String> attributeNames = {};
      final Map<int, List<AttributeValueInput>> attributeInputs = {};
      
      if (event.tempAttributes.isNotEmpty) {
        int slot = 1;
        for (var attr in event.tempAttributes) {
          final attrId = attr['attribute_id'] as int;
          final attrName = attr['name'] as String;
          attributeSlots[slot] = attrId;
          attributeNames[slot] = attrName;
          print('🔍 DEBUG: Set attributeSlots[$slot] = $attrId ($attrName)');
          slot++;
          if (slot > 2) break;
        }
      }
      
      print('🔍 DEBUG: Final attributeSlots = $attributeSlots');
      print('🔍 DEBUG: Restoring ${event.tempVariants.length} variants');
      
      for (var variant in event.tempVariants) {
        print('🔍 DEBUG: Variant options = ${variant.options}');
        if (variant.options != null) {
          for (var option in variant.options!) {
            final attrId = option.attributeId;
            final value = option.value;
            
            print('🔍 DEBUG: Processing option - attrId: $attrId, value: $value');
            
            if (!attributeInputs.containsKey(attrId)) {
              attributeInputs[attrId] = [];
            }
            
            final existingValues = attributeInputs[attrId]!;
            final valueExists = existingValues.any((input) => input.text == value);
            
            if (!valueExists) {
              // Only create File for local paths, not network URLs
              File? imageFile;
              if (variant.imageUrl != null && 
                  variant.imageUrl!.isNotEmpty &&
                  !variant.imageUrl!.startsWith('http')) {
                imageFile = File(variant.imageUrl!);
              }
              
              attributeInputs[attrId]!.add(AttributeValueInput(
                text: value,
                image: imageFile,
              ));
              print('🔍 DEBUG: Added value "$value" to attrId $attrId');
            }
          }
        }
      }
      
      print('🔍 DEBUG: Final attributeInputs = ${attributeInputs.map((k, v) => MapEntry(k, v.map((i) => i.text).toList()))}');

      final List<Variant> variants = event.tempVariants.cast<Variant>();
      
      emit(VariantState.loaded(
        attributeInputs: attributeInputs,
        attributeSlots: attributeSlots,
        attributeNames: attributeNames,
        generatedVariants: variants,
      ));
      
      if (state is VariantLoaded) {
        final loadedState = state as VariantLoaded;
      } else {
      }
    } catch (e) {
      emit(const VariantState.initial());
    }
  }

  Future<void> _onLoadExistingVariants(
      _LoadExistingVariants event,
      Emitter<VariantState> emit,
      ) async {
    emit(VariantState.editLoaded(
      variants: event.variants,
      initialVariants: event.variants,
      hasUnsavedChanges: false,
    ));
  }

  bool _hasVariantChanges(List<Variant> initial, List<Variant> current) {
    if (initial.length != current.length) return true;
    
    for (int i = 0; i < current.length; i++) {
      final initialVar = initial[i];
      final currVar = current[i];
      
      if (initialVar.price != currVar.price ||
          initialVar.amount != currVar.amount ||
          initialVar.imageUrl != currVar.imageUrl) {
        return true;
      }
    }
    return false;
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

    final hasChanges = _hasVariantChanges(currentState.initialVariants, updatedVariants);
    emit(VariantState.editLoaded(
      variants: updatedVariants,
      initialVariants: currentState.initialVariants,
      hasUnsavedChanges: hasChanges,
    ));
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

    final hasChanges = _hasVariantChanges(currentState.initialVariants, updatedVariants);
    emit(VariantState.editLoaded(
      variants: updatedVariants,
      initialVariants: currentState.initialVariants,
      hasUnsavedChanges: hasChanges,
    ));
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

    final hasChanges = _hasVariantChanges(currentState.initialVariants, updatedVariants);
    emit(VariantState.editLoaded(
      variants: updatedVariants,
      initialVariants: currentState.initialVariants,
      hasUnsavedChanges: hasChanges,
    ));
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

    final hasChanges = _hasVariantChanges(currentState.initialVariants, updatedVariants);
    emit(VariantState.editLoaded(
      variants: updatedVariants,
      initialVariants: currentState.initialVariants,
      hasUnsavedChanges: hasChanges,
    ));
  }

  Future<void> _onSaveExistingVariants(
      _SaveExistingVariants event,
      Emitter<VariantState> emit,
      ) async {
    // Support both VariantLoaded (from restoreTempVariants) and VariantEditLoaded
    List<Variant> variants;
    
    if (state is VariantLoaded) {
      final currentState = state as VariantLoaded;
      variants = List<Variant>.from(currentState.generatedVariants);
    } else if (state is VariantEditLoaded) {
      final currentState = state as VariantEditLoaded;
      variants = currentState.variants;
    } else {
      return;
    }

    final hasInvalidVariant = variants.any(
          (v) => (v.price ?? 0) <= 0 || (v.amount ?? 0) <= 0,
    );

    if (hasInvalidVariant) {
      if (state is VariantLoaded) {
        final currentState = state as VariantLoaded;
        emit(VariantState.loaded(
          attributeInputs: currentState.attributeInputs,
          attributeSlots: currentState.attributeSlots,
          attributeNames: currentState.attributeNames,
          generatedVariants: variants,
          errorMessage: 'Vui lòng nhập giá và số lượng hợp lệ cho tất cả phân loại',
        ));
      } else {
        final currentState = state as VariantEditLoaded;
        emit(VariantState.editLoaded(
          variants: variants,
          initialVariants: currentState.initialVariants,
          hasUnsavedChanges: currentState.hasUnsavedChanges,
          errorMessage: 'Vui lòng nhập giá và số lượng hợp lệ cho tất cả phân loại',
        ));
      }
      return;
    }

    emit(VariantState.loading());

    try {
      final variantsWithUploadedImages = <Variant>[];
      
      for (var variant in variants) {
        String? variantImageUrl = variant.imageUrl;
        
        if (variantImageUrl != null && 
            variantImageUrl.isNotEmpty && 
            File(variantImageUrl).existsSync()) {
          final cloudinaryUrl = await _usecases.uploadImage(File(variantImageUrl));
          if (cloudinaryUrl != null) {
            variantImageUrl = cloudinaryUrl;
          }
        }
        
        variantsWithUploadedImages.add(variant.copyWith(imageUrl: variantImageUrl));
      }
      
      final variantsData = variantsWithUploadedImages.map((v) {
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
        emit(VariantState.error(
          errorMessage: 'Cập nhật thất bại. Vui lòng thử lại.',
        ));
      }
    } catch (e) {
      emit(VariantState.error(
        errorMessage: 'Lỗi khi cập nhật: ${e.toString()}',
      ));
    }
  }
}

