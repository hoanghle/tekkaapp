import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/person/logic/voucher/admin_voucher/admin_voucher_bloc.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_voucher.dart';

class VoucherManagementPage extends StatefulWidget {
  const VoucherManagementPage({super.key});

  @override
  State<VoucherManagementPage> createState() => _VoucherManagementPageState();
}

class _VoucherManagementPageState extends State<VoucherManagementPage> {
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
                    return ListView.separated(
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      shrinkWrap: true,
                      itemCount: state.vouchers.length,
                      itemBuilder: (context, index) {
                        final voucher = state.vouchers[index];
                        return MyVoucher(
                          isMentor: true,
                          name: voucher.name,
                          type: voucher.type,
                          timeStart: voucher.timeStart,
                          timeEnd: voucher.timeEnd,
                          minOrderValue: voucher.minOrderValue,
                          usedQuantity: voucher.userLimit,
                        );
                      },
                    );
                  },
                ),
              ),
              // MyVoucher(),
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
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: MyButton(
                    width: double.infinity,
                    label: "Tạo voucher mới",
                    onTap: () {
                      final bloc = context.read<AdminVoucherBloc>();
                      context.pushNamed('create-voucher-page', extra: bloc);
                    },
                    height: 40,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
