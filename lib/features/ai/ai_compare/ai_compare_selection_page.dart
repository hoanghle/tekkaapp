import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/ai/ai_compare/bloc/ai_compare_bloc.dart';
import 'package:tekka_flutter_project/models/ai_agent/product_compare_response.dart';
import 'package:tekka_flutter_project/models/category/category_model.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';
import 'package:tekka_flutter_project/widgets/my_area_text_field.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_multiple_dropdown.dart';

class AiCompareSelectionPage extends StatefulWidget {
  final List<Category> categories;
  const AiCompareSelectionPage({super.key, required this.categories});

  @override
  State<AiCompareSelectionPage> createState() => _AiCompareSelectionPageState();
}

class _AiCompareSelectionPageState extends State<AiCompareSelectionPage> {
  final TextEditingController _aiAgentController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AiCompareBloc()
        ..add(AiCompareEvent.started(widget.categories.first.id)),
      child: Scaffold(
        backgroundColor: AppColor.whiteColor,
        appBar: const MyAppBar(),
        body: SingleChildScrollView(
          child: Padding(
            padding: AppPadding.pageHorizontalPadding,
            child: BlocConsumer<AiCompareBloc, AiCompareState>(
              listener: (context, state) {
                if (state is Loaded) {
                  if (state.isCompareSuccess) {
                    final List<ProductCompareResponse> products =
                        state.productCompareResponses;
                    final String aiMessage = state.aiMessage;
                    final extra = {
                      "products": products,
                      "aiMessage": aiMessage,
                    };
                    context.pushNamed('ai-compare-result-page', extra: extra);
                  }
                }

                if (state is Error) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.errorMessage)),
                  );
                }
              },
              builder: (context, state) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "So sánh sản phẩm".toUpperCase(),
                      style: AppTextStyle.montStyle.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColor.blackColor,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      "Để nhận được giao diện tốt nhất, Tekka đã đặt giới hạn so sánh tối đa 3 sản phẩm. Mong quý khách thông cảm!",
                      style: AppTextStyle.contentStyle.copyWith(
                        color: AppColor.greyContentColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Danh mục",
                      style: AppTextStyle.contentStyle.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField(
                      dropdownColor: Colors.white,
                      decoration: const InputDecoration(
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
                      value: widget.categories.first,
                      items: widget.categories
                          .map(
                            (e) => DropdownMenuItem(
                              value: e,
                              child: Text(
                                e.name,
                                style: AppTextStyle.contentStyle,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          context
                              .read<AiCompareBloc>()
                              .add(AiCompareEvent.selectCategory(value.id));
                        }
                      },
                    ),
                    const SizedBox(height: 24),
                    if (state.subCategories.isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Danh mục con",
                            style: AppTextStyle.contentStyle.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 10),
                          DropdownButtonFormField(
                            dropdownColor: Colors.white,
                            decoration: const InputDecoration(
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
                            value: state.subCategories.first,
                            items: state.subCategories
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(
                                      e.name,
                                      style: AppTextStyle.contentStyle,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                context.read<AiCompareBloc>().add(
                                    AiCompareEvent.selectSubCategory(value.id));
                              }
                            },
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    Text(
                      "Sản phẩm",
                      style: AppTextStyle.contentStyle.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 10),
                    MyMultipleProductDropList(
                      listData: state.products,
                      selectedItems: state.selectedProducts,
                      hint: "Thêm sản phẩm",
                      onChangeSelectedItem: (value) {
                        context
                            .read<AiCompareBloc>()
                            .add(AiCompareEvent.selectProducts(value));
                      },
                    ),
                    // const SizedBox(height: 24),
                    // Text(
                    //   "Mô tả nhu cầu",
                    //   style: AppTextStyle.contentStyle.copyWith(
                    //     fontWeight: FontWeight.w600,
                    //     fontSize: 16,
                    //   ),
                    // ),
                    // const SizedBox(height: 10),
                    // MyAreaTextField(
                    //   controller: _aiAgentController,
                    //   maxLines: 5,
                    //   hint:
                    //       "Hãy mô tả ngắn gọn nhu cầu của bạn để AI có thể cho bạn sản phẩm hợp lý nhất dựa theo dữ kiện so sánh. Ví dụ: Laptop văn phòng tốt nhất; Sinh viên cần chi phí rẻ,...",
                    // ),
                    const SizedBox(height: 45),
                    !state.isComparing
                        ? MyButton(
                            key: ValueKey(state.selectedProducts.length),
                            label: "Tiến hành so sánh",
                            isDisabled: state.selectedProducts.length < 2,
                            onTap: () {
                              context
                                  .read<AiCompareBloc>()
                                  .add(AiCompareEvent.compare(
                                    products: state.selectedProducts,
                                    // aiInstruction: _aiAgentController.text,
                                  ));
                            },
                          )
                        : Container(
                            width: double.infinity,
                            height: 45,
                            decoration: const BoxDecoration(
                              color: AppColor.disableColor,
                              borderRadius: AppBoxDecoration.buttonBorderRadius,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  "Đang xử lý, bạn chờ chút nhé  ",
                                  style: AppTextStyle.contentStyle
                                      .copyWith(color: AppColor.whiteColor),
                                ),
                                Image.asset(AppString.loadingGif, width: 20),
                              ],
                            ),
                          ),
                    const SizedBox(height: 32),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
