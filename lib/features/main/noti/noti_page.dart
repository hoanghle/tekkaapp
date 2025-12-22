import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/main/noti/bloc/noti_bloc.dart'
    as notiBloc;
import 'package:tekka_flutter_project/features/main/order/bloc/order_bloc.dart'
    as orderBloc;
import 'package:tekka_flutter_project/features/main/order/order_detail_page.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';
import 'package:tekka_flutter_project/widgets/my_tab_item.dart';
import 'package:tekka_flutter_project/widgets/noti_item.dart';

class NotiPage extends StatefulWidget {
  const NotiPage({super.key});

  @override
  State<NotiPage> createState() => _NotiPageState();
}

class _NotiPageState extends State<NotiPage> {
  final PageController _pageController = PageController();
  final ScrollController _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MyAppBar(),
      backgroundColor: AppColor.whiteColor,
      body: Padding(
        padding: AppPadding.pageHorizontalPadding,
        child: BlocConsumer<notiBloc.NotiBloc, notiBloc.NotiState>(
          listener: (context, state) async {
            if (_pageController.hasClients) {
              final int currentPage = _pageController.page?.round() ?? 0;

              if (state.selectedTabIndex != currentPage) {
                _pageController.jumpToPage(state.selectedTabIndex);
              }
            }

            // Scroll tab
            if (_scrollController.hasClients) {
              final offset = (state.selectedTabIndex * 100.0) -
                  (MediaQuery.of(context).size.width / 2) +
                  (100.0 / 2);

              _scrollController.animateTo(
                offset.clamp(0, _scrollController.position.maxScrollExtent),
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            }

            // Navigate order
            if (state is notiBloc.Loaded && state.selectedOrder != null) {
              final shouldRefresh = await Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) => BlocProvider(
                    create: (context) => orderBloc.OrderBloc(),
                    child: OrderDetailPage(order: state.selectedOrder!),
                  ),
                ),
              );

              if (shouldRefresh ?? false) {
                context
                    .read<notiBloc.NotiBloc>()
                    .add(const notiBloc.NotiEvent.started());
              }
            }
          },
          builder: (context, state) {
            if (state is notiBloc.Loaded) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("THÔNG BÁO", style: AppTextStyle.headerStyle),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 45,
                    child: _buildTabs(
                      context,
                      state,
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () {
                        context
                            .read<notiBloc.NotiBloc>()
                            .add(notiBloc.NotiEvent.readAllNoti(
                              isGlobal: state.selectedTabIndex == 1,
                              fromDate: DateTime.now().toString(),
                              toDate: DateTime.now()
                                  .add(const Duration(days: 30))
                                  .toString(),
                            ));
                      },
                      child: Text(
                        "Đọc tất cả",
                        style: AppTextStyle.contentStyle
                            .copyWith(color: AppColor.primaryColor),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: PageView(
                      controller: _pageController,
                      onPageChanged: (index) {
                        context
                            .read<notiBloc.NotiBloc>()
                            .add(notiBloc.NotiEvent.changeTab(index));
                      },
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: _buildNotiSection(state),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: _buildNotiSection(state),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }
            return const Center(
              child: CircularProgressIndicator(color: AppColor.primaryColor),
            );
          },
        ),
      ),
    );
  }

  Widget _buildNotiSection(notiBloc.NotiState state) {
    if (state.selectedTabIndex == 0) {
      if (state.orderNotiList.isEmpty) {
        return const Center(
          child: Text(
            "Không có thông báo nào",
            style: AppTextStyle.contentStyle,
          ),
        );
      }
    } else if (state.selectedTabIndex == 1) {
      if (state.systemNotiList.isEmpty) {
        return const Center(
          child: Text(
            "Không có thông báo nào",
            style: AppTextStyle.contentStyle,
          ),
        );
      }
    }
    return RefreshIndicator(
      onRefresh: () async {
        context
            .read<notiBloc.NotiBloc>()
            .add(notiBloc.NotiEvent.refreshListNoti(state.selectedTabIndex));
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: ListView.separated(
          separatorBuilder: (context, index) => const SizedBox(height: 16),
          shrinkWrap: true,
          itemCount: state.selectedTabIndex == 0
              ? state.orderNotiList.length
              : state.systemNotiList.length,
          itemBuilder: (context, index) {
            if (state.selectedTabIndex == 0) {
              final noti = state.orderNotiList[index];
              return NotiItem(
                isGlobalNoti: false,
                isRead: noti.isRead,
                title: noti.title,
                content: noti.body,
                data: noti.notiData,
                createdAt: noti.createdAt,
                onTap: () {
                  if (!noti.isRead) {
                    context
                        .read<notiBloc.NotiBloc>()
                        .add(notiBloc.NotiEvent.readNoti(
                          noti.id,
                          orderId: noti.notiData?.orderId,
                        ));
                  } else {
                    if (noti.notiData != null) {
                      context.read<notiBloc.NotiBloc>().add(
                          notiBloc.NotiEvent.getOrder(noti.notiData!.orderId));
                    }
                  }
                },
              );
            } else if (state.selectedTabIndex == 1) {
              final noti = state.systemNotiList[index];
              return NotiItem(
                isGlobalNoti: true,
                isRead: noti.isRead,
                title: noti.title,
                content: noti.body,
                data: noti.notiData,
                createdAt: noti.createdAt,
                onTap: () {
                  if (!noti.isRead) {
                    context
                        .read<notiBloc.NotiBloc>()
                        .add(notiBloc.NotiEvent.readNoti(noti.id));
                  }
                },
              );
            } else {
              return Container();
            }
          },
        ),
      ),
    );
  }

  Widget _buildTabs(BuildContext context, notiBloc.NotiState state) {
    return ListView.builder(
      controller: _scrollController,
      shrinkWrap: true,
      scrollDirection: Axis.horizontal,
      itemCount: 2,
      itemBuilder: (context, index) {
        return MyTabItem(
          text: [
            // "Đơn hàng ${state.unreadOrderCount == 0 ? "" : "(${state.unreadOrderCount})"}",
            // "Hệ thống ${state.unreadSystemCount == 0 ? "" : "(${state.unreadSystemCount})"}",
            "Đơn hàng",
            "Hệ thống",
          ][index],
          isChosen: state.selectedTabIndex == index,
          itemCount: 2,
          onTap: () {
            context.read<notiBloc.NotiBloc>().add(
                  notiBloc.NotiEvent.changeTab(index),
                );
          },
        );
      },
    );
  }
}
