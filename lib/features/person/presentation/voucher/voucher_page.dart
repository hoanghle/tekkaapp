import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/person/logic/voucher/user_voucher/user_voucher_bloc.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';
import 'package:tekka_flutter_project/widgets/my_text_field.dart';
import 'package:tekka_flutter_project/widgets/my_voucher.dart';

class VoucherPage extends StatefulWidget {
  const VoucherPage({super.key});

  @override
  State<VoucherPage> createState() => _VoucherPageState();
}

class _VoucherPageState extends State<VoucherPage> {
  final TextEditingController _searchController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          UserVoucherBloc()..add(const UserVoucherEvent.started()),
      child: Scaffold(
        backgroundColor: AppColor.whiteColor,
        appBar: const MyAppBar(),
        body: Padding(
          padding: AppPadding.pageHorizontalPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Kho voucher".toUpperCase(),
                  style: AppTextStyle.headerStyle),
              Expanded(
                child: BlocConsumer<UserVoucherBloc, UserVoucherState>(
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
                        MyTextField(
                          controller: _searchController,
                          hintText: "Thêm mã voucher",
                          onSubmit: (value) => {
                            context
                                .read<UserVoucherBloc>()
                                .add(UserVoucherEvent.applyVoucher(value)),
                          },
                        ),
                        const SizedBox(height: 16),
                        Expanded(
                          child: ListView.separated(
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 12),
                            shrinkWrap: true,
                            itemCount: state.vouchers.length,
                            itemBuilder: (context, index) {
                              final voucher = state.vouchers[index];
                              return MyVoucher(
                                code: voucher.code,
                                status: voucher.voucherStatus,
                                remainingQuantity: voucher.usageLimit - voucher.usedCount,
                                name: voucher.name,
                                type: voucher.type,
                                timeStart: voucher.timeStart,
                                timeEnd: voucher.timeEnd,
                                minOrderValue: voucher.minOrderValue,
                                usedQuantity: voucher.userLimit,
                                onDetailedInfoTap: () {
                                  context.pushNamed('detail-voucher-page',
                                      extra: voucher);
                                },
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
