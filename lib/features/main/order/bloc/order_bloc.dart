import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../models/order/order_model.dart';
import '../../../../usecases/order_usecase.dart';

part 'order_event.dart';
part 'order_state.dart';
part 'order_bloc.freezed.dart';

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  OrderBloc() : super(const OrderState.initial()) {
    on<_GetOrdersByUser>(_onGetOrdersByUser);
    on<_CreateOrder>(_onCreateOrder);
    on<_FilterByStatus>(_onFilterByStatus);
    on<_CancelOrder>(_onCancelOrder);
    on<_UserConfirmReceived>(_onUserConfirmReceived);
    on<_GetAllOrders>(_onGetAllOrders);
    on<_AdminUpdateOrderStatus>(_onAdminUpdateOrderStatus);
  }

  final OrderUsecases _orderUsecases = OrderUsecases();

  Future<void> _onGetOrdersByUser(
    _GetOrdersByUser event,
    Emitter<OrderState> emit,
  ) async {
    emit(const OrderState.loading());
    try {
      final List<Order> orders =
          await _orderUsecases.getOrdersByUser(event.userId);
      emit(OrderState.loaded(
        orders: orders,
        filteredOrders: orders,
        selectedStatus: 'all',
      ));
    } catch (e) {
      emit(OrderState.error(e.toString()));
    }
  }

  Future<void> _onCreateOrder(
    _CreateOrder event,
    Emitter<OrderState> emit,
  ) async {
    emit(const OrderState.loading());
    try {
      final Map<String, dynamic> result = await _orderUsecases.createOrder(
        userId: event.userId,
        userName: event.userName,
        userPhone: event.userPhone,
        userAddress: event.userAddress,
        payment: event.payment,
        userNote: event.userNote,
        items: event.items,
        voucher: event.voucher,
      );
      // if payment is VNPAY, create VNPAY payment link
      String? paymentUrl;
      if (event.payment == "VNPAY") {
        final orderId = result["data"]["order_id"];
        final orderCode = result["data"]["order_code"];
        // VNPay requires amount as integer (no decimal), round to nearest VND
        final roundedAmount = event.finalPrice.round().toDouble();
        paymentUrl = await _orderUsecases.createVnpLink(
          orderId: orderId,
          amount: roundedAmount,
          orderInfo: "Thanh toán đơn hàng $orderCode",
        );
      }
      emit(OrderState.created(result, paymentUrl));
    } catch (e) {
      emit(OrderState.error(e.toString()));
    }
  }

  void _onFilterByStatus(
    _FilterByStatus event,
    Emitter<OrderState> emit,
  ) {
    final currentState = state;
    if (currentState is Loaded) {
      List<Order> filteredOrders;

      if (event.status == 'all') {
        filteredOrders = currentState.orders;
      } else if (event.status.contains(',')) {
        // Handle multiple statuses (e.g., "shipping,delivered")
        final statuses = event.status.split(',');
        filteredOrders = currentState.orders
            .where((order) => statuses.contains(order.status))
            .toList();
      } else {
        // Single status
        filteredOrders = currentState.orders
            .where((order) => order.status == event.status)
            .toList();
      }

      emit(OrderState.loaded(
        orders: currentState.orders,
        filteredOrders: filteredOrders,
        selectedStatus: event.status,
      ));
    }
  }

  Future<void> _onCancelOrder(
    _CancelOrder event,
    Emitter<OrderState> emit,
  ) async {
    try {
      await _orderUsecases.cancelOrder(event.orderId);
      emit(const OrderState.cancelled());
    } catch (e) {
      emit(OrderState.error(e.toString()));
    }
  }

  Future<void> _onUserConfirmReceived(
    _UserConfirmReceived event,
    Emitter<OrderState> emit,
  ) async {
    try {
      await _orderUsecases.userConfirmReceived(orderId: event.orderId);
      emit(const OrderState.statusUpdated());
    } catch (e) {
      emit(OrderState.error(e.toString()));
    }
  }

  // Admin handlers
  Future<void> _onGetAllOrders(
    _GetAllOrders event,
    Emitter<OrderState> emit,
  ) async {
    emit(const OrderState.loading());
    try {
      final List<Order> orders = await _orderUsecases.getAllOrders();
      emit(OrderState.loaded(
        orders: orders,
        filteredOrders: orders,
        selectedStatus: 'all',
      ));
    } catch (e) {
      emit(OrderState.error(e.toString()));
    }
  }

  Future<void> _onAdminUpdateOrderStatus(
    _AdminUpdateOrderStatus event,
    Emitter<OrderState> emit,
  ) async {
    try {
      await _orderUsecases.adminUpdateOrderStatus(
        orderId: event.orderId,
        status: event.status,
        cancelReason: event.cancelReason,
      );
      emit(const OrderState.statusUpdated());
    } catch (e) {
      emit(OrderState.error(e.toString()));
    }
  }
}
