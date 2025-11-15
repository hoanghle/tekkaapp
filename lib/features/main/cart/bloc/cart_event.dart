part of 'cart_bloc.dart';

@freezed
class CartEvent with _$CartEvent {
  const factory CartEvent.getCart({required int userId}) = _GetCart;
  const factory CartEvent.addToCart({
    required int productId,
    int? variantId,
    @Default(1) int quantity,
    required int userId,
  }) = _AddToCart;
  const factory CartEvent.updateQuantity({
    required int cartItemId,
    required int quantity,
  }) = _UpdateQuantity;
  const factory CartEvent.removeItem({
    required int cartItemId,
  }) = _RemoveItem;
  const factory CartEvent.toggleSelect(int itemId) = _ToggleSelect;
  const factory CartEvent.toggleSelectAll({required bool select}) = _ToggleSelectAll;
}
