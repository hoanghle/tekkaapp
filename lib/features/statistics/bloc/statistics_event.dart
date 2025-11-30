part of 'statistics_bloc.dart';

@freezed
class StatisticsEvent with _$StatisticsEvent {
  const factory StatisticsEvent.getRevenueByYear({required int year}) = _GetRevenueByYear;
  
  const factory StatisticsEvent.getInventoryByCategory({required int categoryId}) = _GetInventoryByCategory;
  
  const factory StatisticsEvent.getTopProducts({@Default(5) int limit}) = _GetTopProducts;
  
  const factory StatisticsEvent.getOrderStatusStats({@Default("all") String range}) = _GetOrderStatusStats;
  
  const factory StatisticsEvent.getMonthlyProductStats({
    int? year,
    int? month,
  }) = _GetMonthlyProductStats;
}
