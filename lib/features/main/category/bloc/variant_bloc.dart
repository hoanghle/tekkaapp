import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../models/product/attribute_value_input.dart';
import '../../../../models/variant_option/variant_option_model.dart';
import '../../../../models/variants/variant_model.dart';
import '../../../../usecases/category_usecase.dart';
import 'variant_event.dart';
import 'variant_state.dart';

class VariantBloc extends Bloc<VariantEvent, VariantState> {
  final CategoryUsecases _usecases = CategoryUsecases();

  VariantBloc() : super(const VariantState.initial()) {
    on<SelectAttribute>(_onSelectAttribute);
    on<AddAttributeValue>(_onAddAttributeValue);
    on<UpdateAttributeValueText>(_onUpdateAttributeValueText);
    on<UpdateAttributeValueImage>(_onUpdateAttributeValueImage);
    on<RemoveAttributeValue>(_onRemoveAttributeValue);
    on<GenerateVariants>(_onGenerateVariants);
    on<UpdateVariantPrice>(_onUpdateVariantPrice);
    on<UpdateVariantAmount>(_onUpdateVariantAmount);
    on<SubmitVariants>(_onSubmitVariants);
    on<ResetVariantState>(_onResetVariantState);
  }

  // Chọn attribute cho slot
  void _onSelectAttribute(SelectAttribute event, Emitter<VariantState> emit) {
    state.maybeWhen(
      orElse: () {},
      loaded: (attributeInputs, attributeSlots, attributeNames, generatedVariants, errorMessage) {
        final newSlots = Map<int, int>.from(attributeSlots);
        final newNames = Map<int, String>.from(attributeNames);
        final newInputs = Map<int, List<AttributeValueInput>>.from(attributeInputs);

        newSlots[event.slot] = event.attributeId;
        newNames[event.slot] = event.attributeName;

        // Khởi tạo list rỗng cho attribute này nếu chưa có
        if (!newInputs.containsKey(event.attributeId)) {
          newInputs[event.attributeId] = [];
        }

        emit(VariantState.loaded(
          attributeInputs: newInputs,
          attributeSlots: newSlots,
          attributeNames: newNames,
          generatedVariants: generatedVariants,
        ));
      },
    );

    // Nếu là initial state, chuyển sang loaded
    if (state is VariantInitial) {
      final newSlots = {event.slot: event.attributeId};
      final newNames = {event.slot: event.attributeName};
      final newInputs = {event.attributeId: <AttributeValueInput>[]};

      emit(VariantState.loaded(
        attributeInputs: newInputs,
        attributeSlots: newSlots,
        attributeNames: newNames,
      ));
    }
  }

  // Thêm value mới cho attribute
  void _onAddAttributeValue(AddAttributeValue event, Emitter<VariantState> emit) {
    state.maybeWhen(
      orElse: () {},
      loaded: (attributeInputs, attributeSlots, attributeNames, generatedVariants, errorMessage) {
        final newInputs = Map<int, List<AttributeValueInput>>.from(attributeInputs);
        
        if (newInputs.containsKey(event.attributeId)) {
          newInputs[event.attributeId] = [
            ...newInputs[event.attributeId]!,
            AttributeValueInput(),
          ];
        }

        emit(VariantState.loaded(
          attributeInputs: newInputs,
          attributeSlots: attributeSlots,
          attributeNames: attributeNames,
          generatedVariants: generatedVariants,
        ));
      },
    );
  }

  // Cập nhật text của value
  void _onUpdateAttributeValueText(UpdateAttributeValueText event, Emitter<VariantState> emit) {
    state.maybeWhen(
      orElse: () {},
      loaded: (attributeInputs, attributeSlots, attributeNames, generatedVariants, errorMessage) {
        final newInputs = Map<int, List<AttributeValueInput>>.from(attributeInputs);
        
        if (newInputs.containsKey(event.attributeId) &&
            event.valueIndex < newInputs[event.attributeId]!.length) {
          final values = List<AttributeValueInput>.from(newInputs[event.attributeId]!);
          values[event.valueIndex] = values[event.valueIndex].copyWith(text: event.text);
          newInputs[event.attributeId] = values;
        }

        emit(VariantState.loaded(
          attributeInputs: newInputs,
          attributeSlots: attributeSlots,
          attributeNames: attributeNames,
          generatedVariants: generatedVariants,
        ));
      },
    );
  }

  // Cập nhật ảnh của value
  void _onUpdateAttributeValueImage(UpdateAttributeValueImage event, Emitter<VariantState> emit) {
    state.maybeWhen(
      orElse: () {},
      loaded: (attributeInputs, attributeSlots, attributeNames, generatedVariants, errorMessage) {
        final newInputs = Map<int, List<AttributeValueInput>>.from(attributeInputs);
        
        if (newInputs.containsKey(event.attributeId) &&
            event.valueIndex < newInputs[event.attributeId]!.length) {
          final values = List<AttributeValueInput>.from(newInputs[event.attributeId]!);
          values[event.valueIndex] = values[event.valueIndex].copyWith(image: event.image);
          newInputs[event.attributeId] = values;
        }

        emit(VariantState.loaded(
          attributeInputs: newInputs,
          attributeSlots: attributeSlots,
          attributeNames: attributeNames,
          generatedVariants: generatedVariants,
        ));
      },
    );
  }

  // Xóa value
  void _onRemoveAttributeValue(RemoveAttributeValue event, Emitter<VariantState> emit) {
    state.maybeWhen(
      orElse: () {},
      loaded: (attributeInputs, attributeSlots, attributeNames, generatedVariants, errorMessage) {
        final newInputs = Map<int, List<AttributeValueInput>>.from(attributeInputs);
        
        if (newInputs.containsKey(event.attributeId) &&
            event.valueIndex < newInputs[event.attributeId]!.length) {
          final values = List<AttributeValueInput>.from(newInputs[event.attributeId]!);
          values.removeAt(event.valueIndex);
          newInputs[event.attributeId] = values;
        }

        emit(VariantState.loaded(
          attributeInputs: newInputs,
          attributeSlots: attributeSlots,
          attributeNames: attributeNames,
          generatedVariants: generatedVariants,
        ));
      },
    );
  }

  // Generate tất cả variants
  void _onGenerateVariants(GenerateVariants event, Emitter<VariantState> emit) {
    state.maybeWhen(
      orElse: () {},
      loaded: (attributeInputs, attributeSlots, attributeNames, generatedVariants, errorMessage) {
        // Validate: Phải có ít nhất 1 attribute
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

        // Validate: Mỗi attribute phải có ít nhất 1 value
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

        // Generate variants
        final variants = _generateVariantCombinations(
          attributeInputs: attributeInputs,
          attributeSlots: attributeSlots,
          productId: event.productId,
        );

        // Print variants để debug
        print('========== GENERATED VARIANTS ==========');
        print('Total variants: ${variants.length}');
        for (var i = 0; i < variants.length; i++) {
          final v = variants[i];
          print('\n--- Variant ${i + 1} ---');
          print('SKU: ${v.sku}');
          print('Price: ${v.price}');
          print('Amount: ${v.amount}');
          print('Image URL: ${v.imageUrl}');
          print('Options:');
          for (var opt in v.options ?? []) {
            print('  - Attribute ID: ${opt.attributeId}, Value: ${opt.value}');
          }
        }
        print('========================================\n');

        emit(VariantState.loaded(
          attributeInputs: attributeInputs,
          attributeSlots: attributeSlots,
          attributeNames: attributeNames,
          generatedVariants: variants,
        ));
      },
    );
  }

  // Logic generate combinations
  List<Variant> _generateVariantCombinations({
    required Map<int, List<AttributeValueInput>> attributeInputs,
    required Map<int, int> attributeSlots,
    required int productId,
  }) {
    final List<Variant> variants = [];
    final sortedSlots = attributeSlots.keys.toList()..sort();
    
    if (sortedSlots.length == 1) {
      // Chỉ có 1 attribute
      final attrId = attributeSlots[sortedSlots[0]]!;
      final values = attributeInputs[attrId]!;
      
      for (int i = 0; i < values.length; i++) {
        final sku = _generateSKU(
          productId: productId,
          options: [VariantOption(attributeId: attrId, value: values[i].text)],
          index: i,
        );
        
        // Lấy ảnh từ attribute value (nếu có)
        final imageUrl = values[i].image?.path;
        
        variants.add(Variant(
          sku: sku,
          productId: productId,
          price: 0,
          amount: 0,
          imageUrl: imageUrl,
          options: [
            VariantOption(attributeId: attrId, value: values[i].text),
          ],
        ));
      }
    } else if (sortedSlots.length == 2) {
      // 2 attributes - tạo combinations
      // Attribute slot 1 sẽ có ảnh, slot 2 không
      final attr1Id = attributeSlots[1]!; // Slot 1 (có ảnh)
      final attr2Id = attributeSlots[2]!; // Slot 2 (không có ảnh)
      final values1 = attributeInputs[attr1Id]!;
      final values2 = attributeInputs[attr2Id]!;
      
      int index = 0;
      for (var val1 in values1) {
        for (var val2 in values2) {
          final options = [
            VariantOption(attributeId: attr1Id, value: val1.text),
            VariantOption(attributeId: attr2Id, value: val2.text),
          ];
          
          final sku = _generateSKU(
            productId: productId,
            options: options,
            index: index,
          );
          
          // Lấy ảnh từ attribute 1 (val1)
          // Tất cả variants có cùng giá trị attr1 sẽ dùng chung 1 ảnh
          final imageUrl = val1.image?.path;
          
          variants.add(Variant(
            sku: sku,
            productId: productId,
            price: 0,
            amount: 0,
            imageUrl: imageUrl,
            options: options,
          ));
          index++;
        }
      }
    }
    
    return variants;
  }

  // Auto-generate SKU
  String _generateSKU({
    required int productId,
    required List<VariantOption> options,
    required int index,
  }) {
    // Format: {productId}-{attr1Id}{value1}-{attr2Id}{value2}
    final parts = options.map((opt) {
      final valueSlug = _slugify(opt.value ?? '');
      return '${opt.attributeId}$valueSlug';
    }).join('-');
    
    return '$productId-$parts';
  }

  // Convert text to slug
  String _slugify(String text) {
    return text
        .toLowerCase()
        .replaceAll(' ', '')
        .replaceAll('đ', 'd')
        .replaceAll('ă', 'a')
        .replaceAll('â', 'a')
        .replaceAll('ê', 'e')
        .replaceAll('ô', 'o')
        .replaceAll('ơ', 'o')
        .replaceAll('ư', 'u')
        .replaceAll(RegExp(r'[àáạảã]'), 'a')
        .replaceAll(RegExp(r'[èéẹẻẽ]'), 'e')
        .replaceAll(RegExp(r'[ìíịỉĩ]'), 'i')
        .replaceAll(RegExp(r'[òóọỏõ]'), 'o')
        .replaceAll(RegExp(r'[ùúụủũ]'), 'u')
        .replaceAll(RegExp(r'[ỳýỵỷỹ]'), 'y');
  }

  // Cập nhật price của variant
  void _onUpdateVariantPrice(UpdateVariantPrice event, Emitter<VariantState> emit) {
    state.maybeWhen(
      orElse: () {},
      loaded: (attributeInputs, attributeSlots, attributeNames, generatedVariants, errorMessage) {
        if (event.variantIndex < generatedVariants.length) {
          final newVariants = List<Variant>.from(generatedVariants);
          newVariants[event.variantIndex] = newVariants[event.variantIndex].copyWith(
            price: event.price,
          );

          emit(VariantState.loaded(
            attributeInputs: attributeInputs,
            attributeSlots: attributeSlots,
            attributeNames: attributeNames,
            generatedVariants: newVariants,
          ));
        }
      },
    );
  }

  // Cập nhật amount của variant
  void _onUpdateVariantAmount(UpdateVariantAmount event, Emitter<VariantState> emit) {
    state.maybeWhen(
      orElse: () {},
      loaded: (attributeInputs, attributeSlots, attributeNames, generatedVariants, errorMessage) {
        if (event.variantIndex < generatedVariants.length) {
          final newVariants = List<Variant>.from(generatedVariants);
          newVariants[event.variantIndex] = newVariants[event.variantIndex].copyWith(
            amount: event.amount,
          );

          emit(VariantState.loaded(
            attributeInputs: attributeInputs,
            attributeSlots: attributeSlots,
            attributeNames: attributeNames,
            generatedVariants: newVariants,
          ));
        }
      },
    );
  }

  // Submit variants
  Future<void> _onSubmitVariants(SubmitVariants event, Emitter<VariantState> emit) async {
    final currentState = state;
    
    if (currentState is! VariantLoaded) {
      return;
    }

    final attributeInputs = currentState.attributeInputs;
    final attributeSlots = currentState.attributeSlots;
    final attributeNames = currentState.attributeNames;
    final generatedVariants = currentState.generatedVariants;

    // Validate: Tất cả variants phải có price và amount > 0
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

    // Lưu variants tạm thời (KHÔNG gọi API ở đây)
    // API sẽ được gọi ở CreateProductPage khi nhấn "Tạo sản phẩm"
    print('========== SAVING TEMP VARIANTS ==========');
    print('Total variants: ${generatedVariants.length}');
    for (var i = 0; i < generatedVariants.length; i++) {
      final v = generatedVariants[i];
      print('Variant ${i + 1}: ${v.options?.map((o) => o.value).join(" - ")} - ${v.price}đ - ${v.amount} items');
    }
    print('=========================================\n');

    // Emit success để quay về CreateProductPage
    emit(VariantState.success(
      attributeInputs: attributeInputs,
      attributeSlots: attributeSlots,
      attributeNames: attributeNames,
      generatedVariants: generatedVariants,
      message: 'Đã tạo ${generatedVariants.length} phân loại!',
    ));
  }

  // Reset state
  void _onResetVariantState(ResetVariantState event, Emitter<VariantState> emit) {
    emit(const VariantState.initial());
  }
}
