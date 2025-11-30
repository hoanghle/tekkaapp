part of 'order_bloc.dart';

@freezed
class OrderState with _$OrderState {
  const factory OrderState.initial() = Initial;
  const factory OrderState.loading() = Loading;
  const factory OrderState.loaded({
    required List<Order> orders,
    required List<Order> filteredOrders,
    @Default('all') String selectedStatus,
  }) = Loaded;
  const factory OrderState.created(Map<String, dynamic> orderData, String? paymentUrl,) = Created;
  const factory OrderState.cancelled() = Cancelled;
  const factory OrderState.statusUpdated() = StatusUpdated;
  const factory OrderState.error(String message) = Error;
}
