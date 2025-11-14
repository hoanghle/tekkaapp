import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../models/cart/cart_item_model.dart';
import '../../../../usecases/cart_usecase.dart';

part 'cart_event.dart';
part 'cart_state.dart';
part 'cart_bloc.freezed.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final CartUsecases _cartUsecases = CartUsecases();
  final Set<int> _selectedItemIds = {};
  
  CartBloc() : super(const CartState.initial()) {
    on<_GetCart>(_onGetCart);
    on<_AddToCart>(_onAddToCart);
    on<_UpdateQuantity>(_onUpdateQuantity);
    on<_RemoveItem>(_onRemoveItem);
    on<_ToggleSelect>(_onToggleSelect);
    on<_ToggleSelectAll>(_onToggleSelectAll);
  }

  Future<void> _onGetCart(_GetCart event, Emitter<CartState> emit) async {
    emit(const CartState.loading());
    try {
      final items = await _cartUsecases.getCart(event.userId);
      emit(CartState.loaded(items));
    } catch (e) {
      emit(CartState.error("Lỗi khi tải giỏ hàng: $e"));
    }
  }

  Future<void> _onAddToCart(_AddToCart event, Emitter<CartState> emit) async {
    try {
      final success = await _cartUsecases.addToCart(
        productId: event.productId,
        variantId: event.variantId,
        quantity: event.quantity,
        userId: event.userId,
      );

      if (!success) {
        emit(const CartState.error("Thêm sản phẩm thất bại"));
      }
    } catch (e) {
      emit(CartState.error("Lỗi khi thêm vào giỏ: $e"));
    }
  }

  Future<void> _onUpdateQuantity(_UpdateQuantity event, Emitter<CartState> emit) async {
    final currentState = state;
    if (currentState is _Loaded) {
      try {
        final success = await _cartUsecases.updateQuantity(
          itemId: event.cartItemId,
          quantity: event.quantity,
        );
        if (success) {
          final updatedItems = currentState.items.map((item) {
            if (item.id == event.cartItemId) {
              return item.copyWith(quantity: event.quantity);
            }
            return item;
          }).toList();

          emit(CartState.loaded(
            updatedItems,
            selectedIds: currentState.selectedIds,
          ));
        } else {
          emit(const CartState.error("Cập nhật số lượng thất bại"));
        }
      } catch (e) {
        emit(CartState.error("Lỗi khi cập nhật số lượng: $e"));
      }
    }
  }

  Future<void> _onRemoveItem(_RemoveItem event, Emitter<CartState> emit) async {
    final currentState = state;
    if (currentState is _Loaded) {
      try {
        print('🔄 CartBloc: Removing item ${event.cartItemId} from backend...');
        final success = await _cartUsecases.removeItem(event.cartItemId);
        print('   Backend response: ${success ? "Success ✅" : "Failed ❌"}');
        
        if (success) {
          final updatedItems = currentState.items
              .where((item) => item.id != event.cartItemId)
              .toList();
          _selectedItemIds.remove(event.cartItemId);
          emit(CartState.loaded(
            updatedItems,
            selectedIds: Set.from(_selectedItemIds),
          ));
          print('   Cart state updated. Remaining items: ${updatedItems.length}');
        } else {
          emit(const CartState.error("Xóa sản phẩm thất bại"));
        }
      } catch (e) {
        print('❌ Error removing item: $e');
        emit(CartState.error("Lỗi khi xóa sản phẩm: $e"));
      }
    } else {
      print('⚠️ CartBloc: Cannot remove item, state is not Loaded');
    }
  }

  void _onToggleSelect(
      _ToggleSelect event,
      Emitter<CartState> emit,
      ) {
    final currentState = state;
    if (currentState is _Loaded) {
      if (_selectedItemIds.contains(event.itemId)) {
        _selectedItemIds.remove(event.itemId);
      } else {
        _selectedItemIds.add(event.itemId);
      }
      emit(CartState.loaded(currentState.items, selectedIds: Set.from(_selectedItemIds)));
    }
  }

  void _onToggleSelectAll(
      _ToggleSelectAll event,
      Emitter<CartState> emit,
      ) {
    final currentState = state;
    if (currentState is _Loaded) {
      if (event.select) {
        _selectedItemIds.addAll(currentState.items.map((item) => item.id));
      } else {
        _selectedItemIds.clear();
      }
      emit(CartState.loaded(currentState.items, selectedIds: Set.from(_selectedItemIds)));
    }
  }
}
