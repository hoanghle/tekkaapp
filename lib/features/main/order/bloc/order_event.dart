part of 'order_bloc.dart';

@freezed
class OrderEvent with _$OrderEvent {
  const factory OrderEvent.getOrdersByUser({required int userId}) = _GetOrdersByUser;

  const factory OrderEvent.createOrder({
    required int userId,
    required String userName,
    required String userPhone,
    required String userAddress,
    required String payment,
    String? userNote,
    required List<Map<String, dynamic>> items,
    Map<String, dynamic>? voucher,
    required double finalPrice,
  }) = _CreateOrder;

  const factory OrderEvent.filterByStatus({required String status}) = _FilterByStatus;
  
  const factory OrderEvent.cancelOrder({required int orderId}) = _CancelOrder;
  
  const factory OrderEvent.userConfirmReceived({required int orderId}) = _UserConfirmReceived;
  
  // Admin events
  const factory OrderEvent.getAllOrders() = _GetAllOrders;
  
  const factory OrderEvent.adminUpdateOrderStatus({
    required int orderId,
    required String status,
    String? cancelReason,
  }) = _AdminUpdateOrderStatus;

  const factory OrderEvent.createVnpayLink({
    required int orderId,
    required String orderCode,
    required int amount,
  }) = _CreateVnpayLink;
}
