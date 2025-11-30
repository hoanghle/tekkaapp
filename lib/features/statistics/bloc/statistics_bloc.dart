import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../models/statistics/monthly_revenue.dart';
import '../../../models/statistics/product_amount.dart';
import '../../../models/statistics/top_product.dart';
import '../../../models/statistics/order_status_stats.dart';
import '../../../models/statistics/product_sales.dart';
import '../../../usecases/statistics_usecase.dart';

part 'statistics_event.dart';
part 'statistics_state.dart';
part 'statistics_bloc.freezed.dart';

class StatisticsBloc extends Bloc<StatisticsEvent, StatisticsState> {
  StatisticsBloc() : super(const StatisticsState.initial()) {
    on<_GetRevenueByYear>(_onGetRevenueByYear);
    on<_GetInventoryByCategory>(_onGetInventoryByCategory);
    on<_GetTopProducts>(_onGetTopProducts);
    on<_GetOrderStatusStats>(_onGetOrderStatusStats);
    on<_GetMonthlyProductStats>(_onGetMonthlyProductStats);
  }

  final StatisticsUseCase _statisticsUseCase = StatisticsUseCase();

  Future<void> _onGetRevenueByYear(
    _GetRevenueByYear event,
    Emitter<StatisticsState> emit,
  ) async {
    emit(const StatisticsState.loading());
    try {
      final revenues = await _statisticsUseCase.getRevenueByYear(event.year);
      emit(StatisticsState.revenueLoaded(revenues: revenues));
    } catch (e) {
      emit(StatisticsState.error(e.toString()));
    }
  }

  Future<void> _onGetInventoryByCategory(
    _GetInventoryByCategory event,
    Emitter<StatisticsState> emit,
  ) async {
    emit(const StatisticsState.loading());
    try {
      final inventory = await _statisticsUseCase.getInventoryByCategory(event.categoryId);
      if (inventory != null) {
        emit(StatisticsState.inventoryLoaded(inventory: inventory));
      } else {
        emit(const StatisticsState.error("Không tìm thấy dữ liệu"));
      }
    } catch (e) {
      emit(StatisticsState.error(e.toString()));
    }
  }

  Future<void> _onGetTopProducts(
    _GetTopProducts event,
    Emitter<StatisticsState> emit,
  ) async {
    emit(const StatisticsState.loading());
    try {
      final products = await _statisticsUseCase.getTopProducts(limit: event.limit);
      emit(StatisticsState.topProductsLoaded(products: products));
    } catch (e) {
      emit(StatisticsState.error(e.toString()));
    }
  }

  Future<void> _onGetOrderStatusStats(
    _GetOrderStatusStats event,
    Emitter<StatisticsState> emit,
  ) async {
    emit(const StatisticsState.loading());
    try {
      final stats = await _statisticsUseCase.getOrderStatusStats(range: event.range);
      if (stats != null) {
        emit(StatisticsState.orderStatusLoaded(stats: stats));
      } else {
        emit(const StatisticsState.error("Không tìm thấy dữ liệu"));
      }
    } catch (e) {
      emit(StatisticsState.error(e.toString()));
    }
  }

  Future<void> _onGetMonthlyProductStats(
    _GetMonthlyProductStats event,
    Emitter<StatisticsState> emit,
  ) async {
    emit(const StatisticsState.loading());
    try {
      final stats = await _statisticsUseCase.getMonthlyProductStats(
        year: event.year,
        month: event.month,
      );
      if (stats != null) {
        emit(StatisticsState.monthlyProductStatsLoaded(stats: stats));
      } else {
        emit(const StatisticsState.error("Không tìm thấy dữ liệu"));
      }
    } catch (e) {
      emit(StatisticsState.error(e.toString()));
    }
  }
}
