import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/person/logic/voucher/admin_voucher/admin_voucher_bloc.dart';
import 'package:tekka_flutter_project/models/voucher/voucher.dart';
import 'package:tekka_flutter_project/models/voucher/voucher_status.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_tab_item.dart';
import 'package:tekka_flutter_project/widgets/my_voucher.dart';

class VoucherManagementPage extends StatefulWidget {
  const VoucherManagementPage({super.key});

  @override
  State<VoucherManagementPage> createState() => _VoucherManagementPageState();
}

class _VoucherManagementPageState extends State<VoucherManagementPage> {
  final ScrollController _tabScrollController = ScrollController();
  final ScrollController _listScrollController = ScrollController();
  final PageController _pageController = PageController();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          AdminVoucherBloc()..add(const AdminVoucherEvent.started()),
      child: Scaffold(
        backgroundColor: AppColor.whiteColor,
        appBar: const MyAppBar(),
        body: Padding(
          padding: AppPadding.pageHorizontalPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Quản lý voucher".toUpperCase(),
                  style: AppTextStyle.headerStyle),
              const SizedBox(height: 24),
              BlocConsumer<AdminVoucherBloc, AdminVoucherState>(
                listener: (context, state) {
                  if (_pageController.hasClients) {
                    final int currentPage = _pageController.page?.round() ?? 0;

                    if (state.selectedIndex != currentPage) {
                      _pageController.jumpToPage(state.selectedIndex);
                    }
                  }

                  // Scroll tab
                  if (_tabScrollController.hasClients) {
                    final offset = (state.selectedIndex * 100.0) -
                        (MediaQuery.of(context).size.width / 2) +
                        (100.0 / 2);

                    _tabScrollController.animateTo(
                      offset.clamp(
                          0, _tabScrollController.position.maxScrollExtent),
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  }
                },
                builder: (context, state) {
                  return SizedBox(
                    height: 45,
                    child: _buildTabs(
                      context,
                      state,
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              Expanded(
                child: BlocConsumer<AdminVoucherBloc, AdminVoucherState>(
                  listener: (context, state) {
                    if (state is Error) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(state.errorMessage),
                        ),
                      );
                    }

                    if (state is Loaded && state.message != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(state.message!),
                        ),
                      );
                    }
                  },
                  builder: (context, state) {
                    if (state is Loading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColor.primaryColor,
                        ),
                      );
                    }
                    return Column(
                      children: [
                        Expanded(
                          child: PageView(
                            controller: _pageController,
                            onPageChanged: (index) {
                              context
                                  .read<AdminVoucherBloc>()
                                  .add(AdminVoucherEvent.changeTab(index));
                            },
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: _buildVoucherSection(state),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: _buildVoucherSection(state),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: Container(
          height: 70,
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xffD1D1D6).withOpacity(0.2),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 2,
                blurRadius: 2,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: BlocBuilder<AdminVoucherBloc, AdminVoucherState>(
            builder: (context, state) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: MyButton(
                      width: double.infinity,
                      label: "Tạo voucher mới",
                      onTap: () {
                        final res = {
                          'bloc': context.read<AdminVoucherBloc>(),
                          'voucher': null
                        };
                        context.pushNamed('create-voucher-page', extra: res);
                      },
                      height: 40,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildVoucherSection(AdminVoucherState state) {
    List<Voucher> vouchers;
    if (state.selectedIndex == 0) {
      vouchers = state.availableVouchers;
    } else {
      vouchers = state.disabledVouchers;
    }
    return ListView.separated(
      controller: _listScrollController,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      shrinkWrap: true,
      itemCount: vouchers.length,
      itemBuilder: (context, index) {
        final voucher = vouchers[index];
        return MyVoucher(
          isAdmin: true,
          name: voucher.name,
          type: voucher.type,
          timeStart: voucher.timeStart,
          timeEnd: voucher.timeEnd,
          remainingQuantity: voucher.usageLimit - voucher.usedCount,
          minOrderValue: voucher.minOrderValue,
          usedQuantity: voucher.userLimit,
          isDisabled: state.selectedIndex == 1,
          status: voucher.voucherStatus,
          code: voucher.code,
          onEditTap: () {
            final res = {
              'bloc': context.read<AdminVoucherBloc>(),
              'voucher': voucher
            };
            context.pushNamed(
              'create-voucher-page',
              extra: res,
            );
          },
          onUpdateStatusTap: () {
            _showWarningDialog(context, voucher);
          },
          onDetailedInfoTap: () {
            context.pushNamed('detail-voucher-page', extra: voucher);
          },
          onCreateAgainTap: () {
            final res = {
              'bloc': context.read<AdminVoucherBloc>(),
              'voucher': voucher,
              'isCreateAgain': true
            };
            context.pushNamed(
              'create-voucher-page',
              extra: res,
            );
          },
        );
      },
    );
  }

  void _showWarningDialog(
    BuildContext context,
    Voucher voucher,
  ) {
    final bloc = context.read<AdminVoucherBloc>();
    showDialog(
      context: context,
      builder: (context) {
        return BlocProvider.value(
          value: bloc,
          child: Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.0),
              side: const BorderSide(
                color: AppColor.alertColor,
                width: 1.0,
              ),
            ),
            insetPadding: AppPadding.pageHorizontalPadding,
            child: Container(
              padding: AppPadding.pageHorizontalPadding,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20.0),
                color: Colors.white,
              ),
              child: BlocBuilder<AdminVoucherBloc, AdminVoucherState>(
                builder: (context, state) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Align(
                        alignment: Alignment.topRight,
                        child: IconButton(
                          icon: const Icon(Icons.close,
                              color: AppColor.blackColor),
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                        ),
                      ),
                      Center(
                        child: Text(
                          "CẢNH BÁO",
                          style: AppTextStyle.contentStyle.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColor.alertColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20.0),
                      Center(
                        child: Text(
                          "Bạn có chắc chắn muốn ${voucher.voucherStatus == VoucherStatus.active ? "vô hiệu hóa" : "kích hoạt"} voucher \"${voucher.name}\"? ${voucher.voucherStatus == VoucherStatus.notStarted ? "Nếu kích hoạt, thời gian bắt đầu sẽ thay đổi." : ""}",
                          style: AppTextStyle.contentStyle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 24.0),
                      Row(
                        children: [
                          Expanded(
                            child: MyButton(
                              label: "Đóng",
                              onTap: () {
                                Navigator.of(context).pop();
                              },
                            ),
                          ),
                          const SizedBox(width: 8.0),
                          Expanded(
                            child: MyButton(
                              label: voucher.voucherStatus == VoucherStatus.active
                                  ? "Vô hiệu hóa"
                                  : "Kích hoạt",
                              buttonColor: AppColor.alertColor,
                              onTap: () {
                                context.read<AdminVoucherBloc>().add(
                                      AdminVoucherEvent.updateStatusVoucher(
                                        id: voucher.id,
                                        isActive: voucher.voucherStatus == VoucherStatus.active ? 0 : 1,
                                      ),
                                    );
                                Navigator.of(context).pop();
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16.0),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTabs(BuildContext context, AdminVoucherState state) {
    return ListView.builder(
      controller: _tabScrollController,
      shrinkWrap: true,
      scrollDirection: Axis.horizontal,
      itemCount: 2,
      itemBuilder: (context, index) {
        return MyTabItem(
          text: [
            "Còn hiệu lực",
            "Không khả dụng",
          ][index],
          isChosen: state.selectedIndex == index,
          itemCount: 2,
          onTap: () {
            context
                .read<AdminVoucherBloc>()
                .add(AdminVoucherEvent.changeTab(index));
          },
        );
      },
    );
  }
}
