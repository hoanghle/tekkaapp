import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/main/noti/bloc/noti_bloc.dart';
import 'package:tekka_flutter_project/widgets/my_tab_item.dart';
import 'package:tekka_flutter_project/widgets/noti_item.dart';

class NotiPage extends StatefulWidget {
  const NotiPage({super.key});

  @override
  State<NotiPage> createState() => _NotiPageState();
}

class _NotiPageState extends State<NotiPage> {
  final ScrollController _scrollController = ScrollController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      body: Padding(
        padding: AppPadding.pageHorizontalPadding,
        child: BlocConsumer<NotiBloc, NotiState>(
          listener: (context, state) {},
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 64),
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
                      context.read<NotiBloc>().add(const NotiEvent.readAllNoti());
                    },
                    child: Text(
                      "Đọc tất cả",
                      style: AppTextStyle.contentStyle
                          .copyWith(color: AppColor.primaryColor),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 16),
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
                          onTap: () {
                            context.read<NotiBloc>().add(NotiEvent.readNoti(noti.id));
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
                          onTap: () {
                            context.read<NotiBloc>().add(NotiEvent.readNoti(noti.id));
                          },
                        );
                      } else {
                        return Container();
                      }
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTabs(BuildContext context, NotiState state) {
    return ListView.builder(
      controller: _scrollController,
      shrinkWrap: true,
      scrollDirection: Axis.horizontal,
      itemCount: 2,
      itemBuilder: (context, index) {
        return MyTabItem(
          text: [
            "Đơn hàng",
            "Hệ thống",
          ][index],
          isChosen: state.selectedTabIndex == index,
          itemCount: 2,
          onTap: () {
            context.read<NotiBloc>().add(
                  NotiEvent.changeTab(index),
                );
          },
        );
      },
    );
  }
}
