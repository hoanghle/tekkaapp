part of 'statistics_bloc.dart';

@freezed
class StatisticsState with _$StatisticsState {
  const factory StatisticsState.initial() = Initial;
  
  const factory StatisticsState.loading() = StatisticsLoading;
  
  const factory StatisticsState.revenueLoaded({
    required List<MonthlyRevenue> revenues,
  }) = RevenueLoaded;
  
  const factory StatisticsState.inventoryLoaded({
    required ProductAmount inventory,
  }) = InventoryLoaded;
  
  const factory StatisticsState.topProductsLoaded({
    required List<TopProduct> products,
  }) = TopProductsLoaded;
  
  const factory StatisticsState.orderStatusLoaded({
    required OrderStatusStats stats,
  }) = OrderStatusLoaded;
  
  const factory StatisticsState.monthlyProductStatsLoaded({
    required ProductSales stats,
  }) = MonthlyProductStatsLoaded;
  
  const factory StatisticsState.error(String message) = StatisticsError;
}
