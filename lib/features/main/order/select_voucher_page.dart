import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/models/voucher/voucher.dart';
import 'package:tekka_flutter_project/models/voucher/voucher_status.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_text_field.dart';

import 'bloc/voucher_bloc.dart';

class SelectVoucherPage extends StatefulWidget {
  final Voucher? selectedVoucher;
  final double orderTotal;
  final List<int> productIds;

  const SelectVoucherPage({
    super.key,
    this.selectedVoucher,
    required this.orderTotal,
    required this.productIds,
  });

  @override
  State<SelectVoucherPage> createState() => _SelectVoucherPageState();
}

class _SelectVoucherPageState extends State<SelectVoucherPage> {
  final TextEditingController _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  String _formatCurrency(double amount) {
    return NumberFormat('#,###', 'vi_VN').format(amount);
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  bool _canUseVoucher(Voucher voucher) {
    final now = DateTime.now();
    final isActive = voucher.voucherStatus == VoucherStatus.active;
    final isNotExpired = now.isBefore(voucher.timeEnd);
    final isStarted = now.isAfter(voucher.timeStart);
    final meetsMinOrder = widget.orderTotal >= voucher.minOrderValue;
    final hasUsageLeft = voucher.usedCount < voucher.usageLimit;

    return isActive &&
        isNotExpired &&
        isStarted &&
        meetsMinOrder &&
        hasUsageLeft;
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => VoucherBloc()
        ..add(VoucherEvent.loadVouchers(widget.productIds))
        ..add(VoucherEvent.selectVoucher(voucher: widget.selectedVoucher)),
      child: Scaffold(
        backgroundColor: AppColor.whiteColor,
        appBar: const MyAppBar(title: 'CHỌN VOUCHER'),
        body: BlocConsumer<VoucherBloc, VoucherState>(
          listener: (context, state) {
            if (state is CodeApplied) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColor.primaryColor,
                ),
              );
              _codeController.clear();
            } else if (state is Error) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColor.alertColor,
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is Initial ||
                state is Loading ||
                state is ApplyingCode ||
                state is CodeApplied) {
              return const Center(child: CircularProgressIndicator(
                color: AppColor.primaryColor,
              ));
            }

            if (state is Error) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 64, color: AppColor.alertColor),
                    const SizedBox(height: 16),
                    Text(state.message),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        context
                            .read<VoucherBloc>()
                            .add(VoucherEvent.loadVouchers(widget.productIds));
                      },
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
              );
            }

            if (state is Loaded) {
              final List<Voucher> availableVouchers = state.availableVouchers;
              final List<Voucher> allVouchers = state.allVouchers;
              final Voucher? selectedVoucher = state.selectedVoucher;
              return Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: AppColor.whiteColor,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                            child: MyTextField(
                          controller: _codeController,
                          hintText: "Nhập mã voucher",
                        )),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: () {
                            if (_codeController.text.isNotEmpty) {
                              context.read<VoucherBloc>().add(
                                    VoucherEvent.applyVoucherCode(
                                      code: _codeController.text,
                                      productIds: widget.productIds,
                                    ),
                                  );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColor.primaryColor,
                            minimumSize: const Size(0, 48),
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            'Áp dụng',
                            style: AppTextStyle.lableStyle.copyWith(
                              color: AppColor.whiteColor,
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (availableVouchers.isNotEmpty) ...[
                          const Text(
                            'Voucher của bạn',
                            style: AppTextStyle.titleStyle,
                          ),
                          const SizedBox(height: 12),
                          ...availableVouchers.map((voucher) =>
                              _buildVoucherCard(
                                  voucher, selectedVoucher, context)),
                          const SizedBox(height: 24),
                        ],
                        if (allVouchers.isNotEmpty) ...[
                          const Text(
                            'Voucher khác',
                            style: AppTextStyle.titleStyle,
                          ),
                          const SizedBox(height: 12),
                          ...allVouchers
                              .where((v) =>
                                  !availableVouchers.any((av) => av.id == v.id))
                              .map((voucher) => _buildVoucherCard(
                                  voucher, selectedVoucher, context)),
                        ],
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(top: BorderSide(color: Colors.black12)),
                    ),
                    child: SafeArea(
                      child: MyButton(
                        label: selectedVoucher != null ? 'Áp dụng' : 'Bỏ qua',
                        onTap: () {
                          context.pop(selectedVoucher);
                        },
                      ),
                    ),
                  ),
                ],
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildVoucherCard(
      Voucher voucher, Voucher? selectedVoucher, BuildContext context) {
    final canUse = _canUseVoucher(voucher);
    final isSelected = selectedVoucher?.id == voucher.id;

    return GestureDetector(
      onTap: canUse
          ? () {
              context.read<VoucherBloc>().add(
                    VoucherEvent.selectVoucher(
                      voucher: isSelected ? null : voucher,
                    ),
                  );
            }
          : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: !canUse
              ? AppColor.greyD9Color.withOpacity(0.3)
              : AppColor.primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppColor.primaryColor
                : AppColor.primaryColor.withOpacity(0.3),
          ),
        ),
        child: Stack(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  voucher.type != "fixed"
                      ? AppString.discountPercentImage
                      : AppString.discountMoneyImage,
                  width: 70,
                  height: 70,
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        voucher.name,
                        style: const TextStyle(
                          fontFamily: AppTextStyle.montFont,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColor.blackColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Đơn tối thiểu ${_formatCurrency(voucher.minOrderValue.toDouble())}đ",
                        style: const TextStyle(
                          fontFamily: AppTextStyle.montFont,
                          fontSize: 12,
                          color: AppColor.blackColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Thời gian: ${_formatDate(voucher.timeStart)} - ${_formatDate(voucher.timeEnd)}",
                        style: const TextStyle(
                          fontFamily: AppTextStyle.montFont,
                          fontSize: 12,
                          color: AppColor.blackColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Lượt sử dụng: ${voucher.userLimit}",
                        style: AppTextStyle.contentStyle.copyWith(
                          color: AppColor.primaryColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                if (canUse)
                  Icon(
                    isSelected ? Icons.check_circle : Icons.circle_outlined,
                    color: isSelected
                        ? AppColor.primaryColor
                        : AppColor.greyIconColor,
                    size: 28,
                  ),
              ],
            ),
            if (!canUse)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColor.alertColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        widget.orderTotal < voucher.minOrderValue
                            ? 'Chưa đủ điều kiện'
                            : 'Không khả dụng',
                        style: AppTextStyle.contentStyle.copyWith(
                          fontSize: AppValue.smallFontSize,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
