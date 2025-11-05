import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/person/logic/voucher/admin_voucher/admin_voucher_bloc.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_product_option_item.dart';
import 'package:tekka_flutter_project/widgets/my_text_field.dart';

class ApplyVoucherScopePage extends StatefulWidget {
  final List<int>? productIds;
  const ApplyVoucherScopePage({super.key, this.productIds});

  @override
  State<ApplyVoucherScopePage> createState() => _ApplyVoucherScopePageState();
}

class _ApplyVoucherScopePageState extends State<ApplyVoucherScopePage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _checkScroll();
    if (widget.productIds != null) {
      context
          .read<AdminVoucherBloc>()
          .add(AdminVoucherEvent.setInitialProductIds(productIds: widget.productIds!));
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: MyAppBar(
        customLeading: BlocBuilder<AdminVoucherBloc, AdminVoucherState>(
          builder: (context, state) {
            return GestureDetector(
              onTap: () {
                _searchController.clear();
                if (widget.productIds == null) {
                  context
                      .read<AdminVoucherBloc>()
                      .add(const AdminVoucherEvent.clearAllInformations());
                }
                Navigator.of(context).pop();
              },
              child: Image.asset(AppString.arrowLeft),
            );
          },
        ),
      ),
      body: Padding(
        padding: AppPadding.pageHorizontalPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Chọn sản phẩm".toUpperCase(),
                style: AppTextStyle.headerStyle),
            const SizedBox(height: 8),
            Expanded(
              child: BlocBuilder<AdminVoucherBloc, AdminVoucherState>(
                builder: (context, state) {
                  if (state is Loading) {
                    return const Center(
                        child: CircularProgressIndicator(
                      color: AppColor.primaryColor,
                    ));
                  }
                  return Column(
                    children: [
                      MyTextField(
                        controller: _searchController,
                        hintText: "Tìm kiếm sản phẩm",
                        onSubmit: (value) {
                          context.read<AdminVoucherBloc>().add(
                              AdminVoucherEvent.searchProducts(search: value));
                        },
                      ),
                      const SizedBox(height: 24),
                      Expanded(
                        child: ListView.separated(
                          controller: _scrollController,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 16),
                          shrinkWrap: true,
                          itemCount: state.products.length,
                          itemBuilder: (context, index) {
                            final product = state.products[index];
                            return MyProductOption(
                              productName: product.name,
                              price: product.price,
                              quantity: product.amount,
                              image: product.imageUrl,
                              isSelected: state.productIds.contains(product.id),
                              onCheck: (value) {
                                context.read<AdminVoucherBloc>().add(
                                      AdminVoucherEvent.chooseProduct(
                                        productId: product.id,
                                        isSelected: value,
                                      ),
                                    );
                              },
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      state.isLoadingMore
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: AppColor.primaryColor,
                              ),
                            )
                          : Container(),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BlocBuilder<AdminVoucherBloc, AdminVoucherState>(
        builder: (context, state) {
          return Container(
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
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(
                        "Đã chọn ${state.productIds.length} sản phẩm",
                        style: AppTextStyle.contentStyle,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: MyButton(
                        label: "Xác nhận",
                        onTap: () {
                          Navigator.of(context).pop();
                        },
                        height: 40,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _checkScroll() {
    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        context
            .read<AdminVoucherBloc>()
            .add(const AdminVoucherEvent.loadMoreProduct());
      }
    });
  }
}
