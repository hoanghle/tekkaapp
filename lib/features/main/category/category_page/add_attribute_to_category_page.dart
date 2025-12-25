import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/widgets/my_select_button.dart';

import '../../../../widgets/cart/confirm_dialog.dart';
import '../../../../widgets/my_app_bar.dart';
import '../../../../widgets/my_button.dart';
import '../../../../widgets/my_search_button.dart';
import '../bloc/category_bloc.dart';

class AddAttributeToCategoryPage extends StatefulWidget {
  const AddAttributeToCategoryPage({
    super.key,
  });

  @override
  State<AddAttributeToCategoryPage> createState() {
    return _AddAttributeToCategoryPageState();
  }
}

class _AddAttributeToCategoryPageState
    extends State<AddAttributeToCategoryPage> {
  final TextEditingController _searchController = TextEditingController();
  int? selectedAttributeId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size myScreen = MediaQuery.of(context).size;

    return WillPopScope(
      onWillPop: () async {
        final shouldPop = await showConfirmDialog(
          context: context,
          title: 'XÁC NHẬN',
          message: 'Các thuộc tính đã chọn sẽ không được lưu. Bạn có chắc muốn quay lại?',
          cancelText: 'Ở lại',
          confirmText: 'Quay lại',
          confirmColor: Colors.red,
        );
        return shouldPop;
      },
      child: Scaffold(
          resizeToAvoidBottomInset: false,
          backgroundColor: AppColor.whiteColor,
          appBar: MyAppBar(
            customLeading: GestureDetector(
              onTap: () async {
                final shouldPop = await showConfirmDialog(
                  context: context,
                  title: 'XÁC NHẬN',
                  message: 'Các thuộc tính đã chọn sẽ không được lưu. Bạn có chắc muốn quay lại?',
                  cancelText: 'Ở lại',
                  confirmText: 'Quay lại',
                  confirmColor: AppColor.primaryColor,
                );
                if (shouldPop && context.mounted) {
                  context.pop();
                }
              },
              child: Image.asset('assets/images/arrow_left.png'),
            ),
          ),
          body: BlocListener<CategoryBloc, CategoryState>(
          listenWhen: (previous, current) => current is Success || current is Error,
          listener: (context, state) {
            if (state is Success) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.green,
                ),
              );
              // Navigate back to product page after showing success message
              Future.delayed(const Duration(milliseconds: 500), () {
                context.goNamed('product-page');
              });
            }
            if (state is Error) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          child: Column(
            children: [
              Padding(
                padding: AppPadding.pageHorizontalPadding,
                child:
                Text(
                  'Thêm thông số kỹ thuật cho danh mục'.toUpperCase(),
                  style: AppTextStyle.headerStyle.copyWith(
                    color: AppColor.blackColor,
                  ),
                ),
              ),
              const SizedBox(height: 24.0),
              Padding(
                padding: AppPadding.pageHorizontalPadding,
                child: MySearchField(
                  hintText: 'Tìm kiếm thuộc tính...',
                  controller: _searchController,
                  onChanged: (query) {
                    context.read<CategoryBloc>().add(
                      CategoryEvent.searchAttributes(query),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8.0),
              Expanded(
                child: BlocBuilder<CategoryBloc, CategoryState>(
                  builder: (context, state) {

                    if (state is LoadedAttributes) {
                      final filteredAttributes = state.attributes
                          .where((attribute) => attribute.name
                          .toLowerCase()
                          .contains(state.searchQuery.toLowerCase()))
                          .toList();

                      if (filteredAttributes.isEmpty) {
                        return const Center(
                          child: Text('Không có thuộc tính nào'),
                        );
                      }

                      return ListView.builder(
                        padding: AppPadding.pageHorizontalPadding,
                        itemCount: filteredAttributes.length,
                        itemBuilder: (context, index) {
                          final attribute = filteredAttributes[index];
                          final isSelected = state.selectedAttributeIds.contains(attribute.id);
                          return MySelectButton(
                            label: attribute.name,
                            isSelected: isSelected,
                            onTap: () {
                              context.read<CategoryBloc>().add(
                                CategoryEvent.attributeToggled(attribute.id),
                              );
                            },
                          );
                        },
                      );
                    }
                    
                    if (state is Error) {
                      print('Error state: ${state.message}');
                      return Center(
                        child: Text(
                          'Lỗi: ${state.message}',
                          style: const TextStyle(color: Colors.red),
                        ),
                      );
                    }
                    
                    return const Center(child: CircularProgressIndicator(
                      color: AppColor.primaryColor,
                    ));
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0, top: 8.0),
                child: MyButton(
                  label: "Xác nhận",
                  width: myScreen.width * 0.45,
                  onTap: () {
                    final bloc = context.read<CategoryBloc>();
                    final state = bloc.state;
                    if (state is LoadedAttributes) {
                      print('>>> Page 2 Xác nhận button pressed');
                      print('>>> tempCategoryName: "${state.tempCategoryName}"');
                      print('>>> tempCategoryParentId: ${state.tempCategoryParentId}');
                      print('>>> selectedAttributeIds: ${state.selectedAttributeIds}');
                      
                      bloc.add(
                        CategoryEvent.createFullCategory(
                          name: state.tempCategoryName ?? '',
                          imageUrl: 'https://via.placeholder.com/150',
                          parentId: state.tempCategoryParentId,
                          attributeIds: state.selectedAttributeIds,
                        ),
                      );
                    }
                  },
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}