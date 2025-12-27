import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/main/category/bloc/category_bloc.dart';
import 'package:tekka_flutter_project/features/statistics/bloc/statistics_bloc.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';

import '../../models/statistics/product_amount.dart';

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: const MyAppBar(
        isLeadingImplied: false,
      ),
      body: Column(
        children: [
          Padding(
            padding: AppPadding.pageHorizontalPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "THỐNG KÊ",
                  style: AppTextStyle.headerStyle,
                ),
                const SizedBox(height: 16),
                TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  labelColor: AppColor.primaryColor,
                  unselectedLabelColor: AppColor.greyContentColor,
                  indicatorColor: AppColor.primaryColor,
                  labelStyle: AppTextStyle.subTitleStyle,
                  unselectedLabelStyle: AppTextStyle.contentStyle,
                  labelPadding: const EdgeInsets.symmetric(horizontal: 16),
                  tabs: const [
                    Tab(text: "Doanh thu"),
                    Tab(text: "Sản phẩm bán chạy"),
                    Tab(text: "Trạng thái đơn"),
                    Tab(text: "Chi tiết tháng"),
                    Tab(text: "Tồn kho"),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _RevenueTab(),
                _TopProductsTab(),
                _OrderStatusTab(),
                _MonthlyProductStatsTab(),
                _InventoryTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RevenueTab extends StatefulWidget {
  @override
  State<_RevenueTab> createState() => _RevenueTabState();
}

class _RevenueTabState extends State<_RevenueTab> {
  int selectedYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    context.read<StatisticsBloc>().add(
          StatisticsEvent.getRevenueByYear(year: selectedYear),
        );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: AppPadding.pageHorizontalPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Row(
              children: [
                const Text(
                  "Năm: ",
                  style: AppTextStyle.contentStyle,
                ),
                const Spacer(),
                SizedBox(
                  width: 130,
                  child: DropdownButtonFormField<int>(
                    dropdownColor: AppColor.whiteColor,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: AppBoxDecoration.cardBorderRadius,
                        borderSide: BorderSide(
                          color: AppColor.greyBorderColor,
                          width: 1.0,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: AppBoxDecoration.cardBorderRadius,
                        borderSide: BorderSide(
                          color: AppColor.primaryColor,
                          width: 1.0,
                        ),
                      ),
                    ),
                    value: selectedYear,
                    items: List.generate(
                      DateTime.now().year - 2021 + 1,
                      (index) {
                        int year = 2021 + index;
                        return DropdownMenuItem(
                          value: year,
                          child: Text(year.toString()),
                        );
                      },
                    ),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          selectedYear = value;
                        });
                        _loadData();
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            BlocBuilder<StatisticsBloc, StatisticsState>(
              builder: (context, state) {
                if (state is StatisticsLoading) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColor.primaryColor,
                    ),
                  );
                }

                if (state is RevenueLoaded) {
                  final revenues = state.revenues;
                  final totalRevenue = revenues.fold<double>(
                    0,
                    (sum, item) => sum + item.revenue,
                  );

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Tổng doanh thu: ${NumberFormat('#,###', 'vi').format(totalRevenue)} VNĐ",
                        style: AppTextStyle.titleStyle.copyWith(
                          color: AppColor.primaryColor,
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 250,
                        child: BarChart(
                          BarChartData(
                            barGroups: revenues
                                .map(
                                  (value) => BarChartGroupData(
                                    x: value.month,
                                    barRods: [
                                      BarChartRodData(
                                        toY: value.revenue,
                                        color: AppColor.primaryColor,
                                        width: 16,
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(4),
                                          topRight: Radius.circular(4),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                                .toList(),
                            barTouchData: BarTouchData(
                              touchTooltipData: BarTouchTooltipData(
                                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                  return BarTooltipItem(
                                    '${NumberFormat('#,###', 'vi').format(rod.toY.toInt())} VNĐ',
                                    const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  );
                                },
                              ),
                            ),
                            titlesData: FlTitlesData(
                              leftTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, meta) {
                                    return Text(
                                      'T${value.toInt()}',
                                      style: AppTextStyle.contentStyle.copyWith(
                                        fontSize: AppValue.smallFontSize,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            gridData: const FlGridData(show: false),
                            borderData: FlBorderData(show: false),
                          ),
                        ),
                      ),
                    ],
                  );
                }

                if (state is StatisticsError) {
                  return Center(
                    child: Text(
                      state.message,
                      style: AppTextStyle.contentStyle.copyWith(
                        color: AppColor.alertColor,
                      ),
                    ),
                  );
                }

                return const Center(
                  child: Text("Chọn năm để xem thống kê"),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TopProductsTab extends StatefulWidget {
  @override
  State<_TopProductsTab> createState() => _TopProductsTabState();
}

class _TopProductsTabState extends State<_TopProductsTab> {
  int limit = 5;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    context.read<StatisticsBloc>().add(
          StatisticsEvent.getTopProducts(limit: limit),
        );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: AppPadding.pageHorizontalPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Row(
              children: [
                const Text(
                  "Số lượng: ",
                  style: AppTextStyle.contentStyle,
                ),
                const Spacer(),
                SizedBox(
                  width: 100,
                  child: DropdownButtonFormField<int>(
                    dropdownColor: AppColor.whiteColor,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: AppBoxDecoration.cardBorderRadius,
                        borderSide: BorderSide(
                          color: AppColor.greyBorderColor,
                          width: 1.0,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: AppBoxDecoration.cardBorderRadius,
                        borderSide: BorderSide(
                          color: AppColor.primaryColor,
                          width: 1.0,
                        ),
                      ),
                    ),
                    value: limit,
                    items: [5, 10, 15, 20]
                        .map(
                          (e) => DropdownMenuItem(
                            value: e,
                            child: Text("Top $e"),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          limit = value;
                        });
                        _loadData();
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            BlocBuilder<StatisticsBloc, StatisticsState>(
              builder: (context, state) {
                if (state is StatisticsLoading) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColor.primaryColor,
                    ),
                  );
                }

                if (state is TopProductsLoaded) {
                  final products = state.products;

                  if (products.isEmpty) {
                    return const Center(
                      child: Text("Chưa có dữ liệu"),
                    );
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: products.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColor.whiteColor,
                          border: Border.all(
                            color: AppColor.greyBorderColor,
                          ),
                          borderRadius: AppBoxDecoration.cardBorderRadius,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColor.primaryColor,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Center(
                                child: Text(
                                  "${index + 1}",
                                  style: AppTextStyle.titleStyle.copyWith(
                                    color: AppColor.whiteColor,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.name,
                                    style: AppTextStyle.subTitleStyle,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Đã bán: ${product.sold}",
                                    style: AppTextStyle.contentStyle.copyWith(
                                      color: AppColor.greyContentColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              "${NumberFormat('#,###', 'vi').format(product.revenue)} VNĐ",
                              style: AppTextStyle.subTitleStyle.copyWith(
                                color: AppColor.primaryColor,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                }

                if (state is StatisticsError) {
                  return Center(
                    child: Text(
                      state.message,
                      style: AppTextStyle.contentStyle.copyWith(
                        color: AppColor.alertColor,
                      ),
                    ),
                  );
                }

                return const Center(
                  child: Text("Đang tải..."),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderStatusTab extends StatefulWidget {
  @override
  State<_OrderStatusTab> createState() => _OrderStatusTabState();
}

class _OrderStatusTabState extends State<_OrderStatusTab> {
  String selectedRange = "all";

  final Map<String, String> rangeOptions = {
    "all": "Tất cả",
    "today": "Hôm nay",
    "this_week": "Tuần này",
    "this_month": "Tháng này",
    "this_year": "Năm này",
  };

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    context.read<StatisticsBloc>().add(
          StatisticsEvent.getOrderStatusStats(range: selectedRange),
        );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: AppPadding.pageHorizontalPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Row(
              children: [
                const Text(
                  "Khoảng thời gian: ",
                  style: AppTextStyle.contentStyle,
                ),
                const Spacer(),
                SizedBox(
                  width: 150,
                  child: DropdownButtonFormField<String>(
                    dropdownColor: AppColor.whiteColor,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: AppBoxDecoration.cardBorderRadius,
                        borderSide: BorderSide(
                          color: AppColor.greyBorderColor,
                          width: 1.0,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: AppBoxDecoration.cardBorderRadius,
                        borderSide: BorderSide(
                          color: AppColor.primaryColor,
                          width: 1.0,
                        ),
                      ),
                    ),
                    value: selectedRange,
                    items: rangeOptions.entries
                        .map(
                          (e) => DropdownMenuItem(
                            value: e.key,
                            child: Text(e.value),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          selectedRange = value;
                        });
                        _loadData();
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            BlocBuilder<StatisticsBloc, StatisticsState>(
              builder: (context, state) {
                if (state is StatisticsLoading) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColor.primaryColor,
                    ),
                  );
                }

                if (state is OrderStatusLoaded) {
                  final stats = state.stats;
                  final total = stats.pending +
                      stats.confirmed +
                      stats.shipping +
                      stats.delivered +
                      stats.completed +
                      stats.cancelled;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Tổng đơn hàng: $total",
                        style: AppTextStyle.titleStyle.copyWith(
                          color: AppColor.primaryColor,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _buildStatusCard("Chờ xác nhận", stats.pending,
                          AppColor.orangeColor),
                      const SizedBox(height: 12),
                      _buildStatusCard(
                          "Đã xác nhận", stats.confirmed, AppColor.lightBlueColor),
                      const SizedBox(height: 12),
                      _buildStatusCard(
                          "Đang giao", stats.shipping, AppColor.darkBlueColor),
                      const SizedBox(height: 12),
                      _buildStatusCard(
                          "Đã giao", stats.delivered, AppColor.tealColor),
                      const SizedBox(height: 12),
                      _buildStatusCard(
                          "Hoàn thành", stats.completed, Colors.green),
                      const SizedBox(height: 12),
                      _buildStatusCard(
                          "Đã hủy", stats.cancelled, AppColor.alertColor),
                    ],
                  );
                }

                if (state is StatisticsError) {
                  return Center(
                    child: Text(
                      state.message,
                      style: AppTextStyle.contentStyle.copyWith(
                        color: AppColor.alertColor,
                      ),
                    ),
                  );
                }

                return const Center(
                  child: Text("Đang tải..."),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(String title, int count, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        border: Border.all(color: AppColor.greyBorderColor),
        borderRadius: AppBoxDecoration.cardBorderRadius,
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 40,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: AppTextStyle.subTitleStyle,
            ),
          ),
          Text(
            count.toString(),
            style: AppTextStyle.titleStyle.copyWith(
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthlyProductStatsTab extends StatefulWidget {
  @override
  State<_MonthlyProductStatsTab> createState() =>
      _MonthlyProductStatsTabState();
}

class _MonthlyProductStatsTabState extends State<_MonthlyProductStatsTab> {
  int selectedMonth = DateTime.now().month;
  int selectedYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    context.read<StatisticsBloc>().add(
          StatisticsEvent.getMonthlyProductStats(
            year: selectedYear,
            month: selectedMonth,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: AppPadding.pageHorizontalPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Row(
              children: [
                const Text(
                  "Tháng: ",
                  style: AppTextStyle.contentStyle,
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 80,
                  child: DropdownButtonFormField<int>(
                    dropdownColor: AppColor.whiteColor,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: AppBoxDecoration.cardBorderRadius,
                        borderSide: BorderSide(
                          color: AppColor.greyBorderColor,
                          width: 1.0,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: AppBoxDecoration.cardBorderRadius,
                        borderSide: BorderSide(
                          color: AppColor.primaryColor,
                          width: 1.0,
                        ),
                      ),
                    ),
                    value: selectedMonth,
                    items: List.generate(
                      12,
                      (index) => DropdownMenuItem(
                        value: index + 1,
                        child: Text("${index + 1}"),
                      ),
                    ),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          selectedMonth = value;
                        });
                        _loadData();
                      }
                    },
                  ),
                ),
                const SizedBox(width: 16),
                const Text(
                  "Năm: ",
                  style: AppTextStyle.contentStyle,
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 100,
                  child: DropdownButtonFormField<int>(
                    dropdownColor: AppColor.whiteColor,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: AppBoxDecoration.cardBorderRadius,
                        borderSide: BorderSide(
                          color: AppColor.greyBorderColor,
                          width: 1.0,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: AppBoxDecoration.cardBorderRadius,
                        borderSide: BorderSide(
                          color: AppColor.primaryColor,
                          width: 1.0,
                        ),
                      ),
                    ),
                    value: selectedYear,
                    items: List.generate(
                      DateTime.now().year - 2021 + 1,
                      (index) {
                        int year = 2021 + index;
                        return DropdownMenuItem(
                          value: year,
                          child: Text(year.toString()),
                        );
                      },
                    ),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          selectedYear = value;
                        });
                        _loadData();
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            BlocBuilder<StatisticsBloc, StatisticsState>(
              builder: (context, state) {
                if (state is StatisticsLoading) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColor.primaryColor,
                    ),
                  );
                }

                if (state is MonthlyProductStatsLoaded) {
                  final stats = state.stats;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Số lượng sản phẩm bán được: ${NumberFormat('#,###').format(stats.total?.totalSold ?? 0)}",
                        style: AppTextStyle.titleStyle,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Tổng doanh thu: ${NumberFormat('#,###', 'vi').format(stats.total?.totalRevenue ?? 0)} VNĐ",
                        style: AppTextStyle.titleStyle.copyWith(
                          color: AppColor.primaryColor,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        "Số lượng bán theo ngày",
                        style: AppTextStyle.subTitleStyle.copyWith(
                          color: AppColor.primaryColor,
                        ),
                      ),
                      const SizedBox(height: 16),
                      stats.daySaleAmount == null || stats.daySaleAmount!.isEmpty
                          ? const SizedBox(
                              height: 250,
                              child: Center(
                                child: Text("Chưa có dữ liệu"),
                              ),
                            )
                          : SizedBox(
                              height: 250,
                              child: BarChart(
                                BarChartData(
                                  alignment: BarChartAlignment.spaceAround,
                                  maxY: (stats.daySaleAmount!
                                              .map((e) => e.sold)
                                              .reduce((a, b) => a > b ? a : b)
                                              .toDouble()) *
                                          1.2,
                                  barGroups: stats.daySaleAmount!
                                      .map(
                                        (value) => BarChartGroupData(
                                          x: value.day,
                                          barRods: [
                                            BarChartRodData(
                                              toY: value.sold.toDouble(),
                                              color: AppColor.primaryColor,
                                              width: 20,
                                              borderRadius: const BorderRadius.only(
                                                topLeft: Radius.circular(4),
                                                topRight: Radius.circular(4),
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                                      .toList(),
                            titlesData: FlTitlesData(
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 40,
                                  interval: 1,
                                  getTitlesWidget: (value, meta) {
                                    if (value % 1 == 0) {
                                      return Text(
                                        value.toInt().toString(),
                                        style: AppTextStyle.contentStyle.copyWith(
                                          fontSize: AppValue.smallFontSize,
                                          color: AppColor.greyContentColor,
                                        ),
                                      );
                                    }
                                    return const SizedBox.shrink();
                                  },
                                ),
                              ),
                              topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 30,
                                  getTitlesWidget: (value, meta) {
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Text(
                                        value.toInt().toString(),
                                        style: AppTextStyle.contentStyle.copyWith(
                                          fontSize: AppValue.smallFontSize,
                                          color: AppColor.greyContentColor,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            gridData: FlGridData(
                              show: true,
                              drawVerticalLine: true,
                              drawHorizontalLine: true,
                              horizontalInterval: 1,
                              verticalInterval: 1,
                              getDrawingHorizontalLine: (value) {
                                return FlLine(
                                  color: AppColor.greyBorderColor.withOpacity(0.2),
                                  strokeWidth: 1,
                                  dashArray: [5, 5],
                                );
                              },
                              getDrawingVerticalLine: (value) {
                                return FlLine(
                                  color: AppColor.greyBorderColor.withOpacity(0.2),
                                  strokeWidth: 1,
                                  dashArray: [5, 5],
                                );
                              },
                            ),
                            borderData: FlBorderData(
                              show: true,
                              border: Border.all(
                                color: AppColor.greyContentColor,
                                width: 1,
                              ),
                            ),
                            barTouchData: BarTouchData(
                              enabled: true,
                              touchTooltipData: BarTouchTooltipData(
                                getTooltipColor: (group) => AppColor.primaryColor,
                                tooltipPadding: const EdgeInsets.all(8),
                                tooltipMargin: 8,
                                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                  return BarTooltipItem(
                                    '${rod.toY.toInt()} sản phẩm',
                                    AppTextStyle.contentStyle.copyWith(
                                      color: AppColor.whiteColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  );
                                },
                              ),
                            ),
                                ),
                              ),
                            ),
                      const SizedBox(height: 24),
                      Text(
                        "Tỷ lệ sản phẩm",
                        style: AppTextStyle.subTitleStyle.copyWith(
                          color: AppColor.primaryColor,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 250,
                        child: stats.productTotalSale == null ||
                                stats.productTotalSale!.isEmpty
                            ? const Center(
                                child: Text("Chưa có dữ liệu"),
                              )
                            : PieChart(
                                PieChartData(
                                  sections: stats.productTotalSale!
                                      .map(
                                        (product) {
                                          final shortName = product.productName.length > 15
                                              ? '${product.productName.substring(0, 15)}...'
                                              : product.productName;
                                          return PieChartSectionData(
                                            color: _getRandomLightColor(),
                                            value: product.sold.toDouble(),
                                            title:
                                                "$shortName\n${product.percent.toStringAsFixed(1)}%",
                                            radius: 100,
                                            titleStyle:
                                                AppTextStyle.contentStyle.copyWith(
                                              color: AppColor.whiteColor,
                                              fontWeight: FontWeight.bold,
                                              fontSize: AppValue.smallFontSize,
                                            ),
                                          );
                                        },
                                      )
                                      .toList(),
                                  sectionsSpace: 2,
                                ),
                              ),
                      ),
                    ],
                  );
                }

                if (state is StatisticsError) {
                  return Center(
                    child: Text(
                      state.message,
                      style: AppTextStyle.contentStyle.copyWith(
                        color: AppColor.alertColor,
                      ),
                    ),
                  );
                }

                return const Center(
                  child: Text("Đang tải..."),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Color _getRandomLightColor() {
    Random random = Random();
    int r = 128 + random.nextInt(128);
    int g = 128 + random.nextInt(128);
    int b = 128 + random.nextInt(128);
    return Color.fromARGB(255, r, g, b);
  }
}

class _InventoryTab extends StatefulWidget {
  @override
  State<_InventoryTab> createState() => _InventoryTabState();
}

class _InventoryTabState extends State<_InventoryTab> {
  int? selectedCategoryId;
  bool _categoriesLoaded = false;

  void _loadData() {
    if (selectedCategoryId != null) {
      context.read<StatisticsBloc>().add(
            StatisticsEvent.getInventoryByCategory(
              categoryId: selectedCategoryId!,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: AppPadding.pageHorizontalPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            BlocBuilder<CategoryBloc, CategoryState>(
              builder: (context, categoryState) {
                if (!_categoriesLoaded && categoryState is! LoadedCategories) {
                  _categoriesLoaded = true;
                  Future.microtask(() {
                    context.read<CategoryBloc>().add(const CategoryEvent.getAllCategories());
                  });
                }
                
                if (categoryState is LoadedCategories) {
                  final categories = categoryState.categories;

                  return Row(
                    children: [
                      const Text(
                        "Danh mục: ",
                        style: AppTextStyle.contentStyle,
                      ),
                      const Spacer(),
                      SizedBox(
                        width: 200,
                        child: DropdownButtonFormField<int>(
                          dropdownColor: AppColor.whiteColor,
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: AppBoxDecoration.cardBorderRadius,
                              borderSide: BorderSide(
                                color: AppColor.greyBorderColor,
                                width: 1.0,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: AppBoxDecoration.cardBorderRadius,
                              borderSide: BorderSide(
                                color: AppColor.primaryColor,
                                width: 1.0,
                              ),
                            ),
                          ),
                          value: selectedCategoryId,
                          hint: const Text("Chọn danh mục"),
                          items: categories
                              .map(
                                (category) => DropdownMenuItem(
                                  value: category.id,
                                  child: Text(category.name),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                selectedCategoryId = value;
                              });
                              _loadData();
                            }
                          },
                        ),
                      ),
                    ],
                  );
                }
                return const Center(
                  child: CircularProgressIndicator(
                    color: AppColor.primaryColor,
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            BlocBuilder<StatisticsBloc, StatisticsState>(
              builder: (context, state) {
                if (state is StatisticsLoading) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColor.primaryColor,
                    ),
                  );
                }
                if (state is InventoryLoaded) {
                  final inventory = state.inventory;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Danh mục: ${inventory.category}",
                        style: AppTextStyle.titleStyle.copyWith(
                          color: AppColor.primaryColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Tổng số lượng: ${NumberFormat('#,###').format(inventory.totalAmount)}",
                        style: AppTextStyle.subTitleStyle,
                      ),
                      const SizedBox(height: 24),
                      if (inventory.products.isEmpty)
                        const Center(
                          child: Text("Chưa có sản phẩm"),
                        )
                      else
                        _buildInventoryChart(inventory),
                    ],
                  );
                }
                if (state is StatisticsError) {
                  return Center(
                    child: Text(
                      state.message,
                      style: AppTextStyle.contentStyle.copyWith(
                        color: AppColor.alertColor,
                      ),
                    ),
                  );
                }
                return const Center(
                  child: Text("Chọn danh mục để xem thống kê tồn kho"),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInventoryChart(ProductAmount inventory) {
    try {
      final maxAmount = inventory.products.isEmpty
          ? 10.0
          : inventory.products.map((e) => e.amount).reduce((a, b) => a > b ? a : b);

      final scaleFactor =
      maxAmount > 1000000 ? 1000000.0 : (maxAmount > 1000 ? 1000.0 : 1.0);
      final scaleLabel =
      scaleFactor == 1000000.0 ? " (triệu)" : (scaleFactor == 1000.0 ? " (nghìn)" : "");

      // tính trục Y
      final scaledMax = maxAmount / scaleFactor;
      final yInterval = _calculateInterval(scaledMax);
      
      // làm tròn Y
      final roundedMaxY = (scaledMax / yInterval).ceil() * yInterval;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: inventory.products.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final product = inventory.products[index];
              final scaledAmount = product.amount / scaleFactor;
              final percentage = (scaledAmount / roundedMaxY * 100).clamp(0, 100);
              
              return Row(
                children: [
                  SizedBox(
                    width: 100,
                    child: Text(
                      product.name,
                      style: AppTextStyle.contentStyle.copyWith(
                        fontSize: AppValue.smallFontSize,
                        color: AppColor.greyContentColor,
                      ),
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Stack(
                      children: [
                        Container(
                          height: 30,
                          decoration: BoxDecoration(
                            color: AppColor.greyBorderColor.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        Container(
                          height: 30,
                          width: double.infinity,
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * (percentage / 100),
                          ),
                          decoration: BoxDecoration(
                            color: AppColor.primaryColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        Container(
                          height: 30,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            NumberFormat('#,###').format(product.amount.toInt()),
                            style: AppTextStyle.contentStyle.copyWith(
                              fontSize: AppValue.smallFontSize,
                              color: percentage > 50 ? AppColor.whiteColor : AppColor.greyContentColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      );
    } catch (e) {
      print("Error building inventory chart: $e");
      return Center(
        child: Text(
          "Lỗi hiển thị biểu đồ: ${e.toString()}",
          style: AppTextStyle.contentStyle.copyWith(
            color: AppColor.alertColor,
          ),
        ),
      );
    }
  }

  double _calculateInterval(double maxValue) {
    if (maxValue <= 10) return 1;
    if (maxValue <= 50) return 5;
    if (maxValue <= 100) return 10;
    if (maxValue <= 500) return 50;
    if (maxValue <= 1000) return 100;
    if (maxValue <= 5000) return 500;
    if (maxValue <= 10000) return 1000;
    return (maxValue / 10).ceilToDouble();
  }
}