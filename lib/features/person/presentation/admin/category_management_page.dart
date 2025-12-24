import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/person/logic/category_management/category_management_bloc.dart';
import 'package:tekka_flutter_project/widgets/category/category_tree.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_text_field.dart';

class CategoryManagementPage extends StatefulWidget {
  const CategoryManagementPage({super.key});

  @override
  State<CategoryManagementPage> createState() => _CategoryManagementPageState();
}

class _CategoryManagementPageState extends State<CategoryManagementPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: const MyAppBar(),
      body: Padding(
        padding: AppPadding.pageHorizontalPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Quản lý danh mục".toUpperCase(),
              style: AppTextStyle.headerStyle,
            ),
            const SizedBox(height: 24),
            Expanded(
              child: BlocConsumer<CategoryManagementBloc, CategoryManagementState>(
                listener: (context, state) {
                  if (state is Loaded && state.message != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(state.message!)),
                    );
                  }

                  if (state is Error) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(state.errorMessage)),
                    );
                  }
                },
                builder: (context, state) {
                  if (state is Loading) {
                    return const Center(child: CircularProgressIndicator(
                      color: AppColor.primaryColor,
                    ));
                  }
                  if (state is Loaded && state.isLoading) {
                    return const Center(child: CircularProgressIndicator(
                      color: AppColor.primaryColor,
                    ));
                  }
                  return SingleChildScrollView(
                    child: CategoryTree(
                      categoryMap: state.categoryTree,
                      onEditTap: (categoryId) {
                        final String categoryName = state.categories
                            .firstWhere((element) => element.id == categoryId)
                            .name;
                        _showEditCategoryDialog(context, categoryId, categoryName);
                      },
                      onDeleteTap: (categoryId) {
                        final String categoryName = state.categories
                            .firstWhere((element) => element.id == categoryId)
                            .name;
                        final int isActive = state.categories
                            .firstWhere((element) => element.id == categoryId)
                            .isActive;
                        _showDeleteCategoryDialog(
                          context,
                          categoryId,
                          categoryName,
                          isActive,
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditCategoryDialog(
      BuildContext context, int categoryId, String categoryName) {
    final bloc = context.read<CategoryManagementBloc>();
    final TextEditingController _categoryController =
        TextEditingController(text: categoryName);
    showDialog(
      context: context,
      builder: (context) {
        return BlocProvider.value(
          value: bloc,
          child: Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.0),
              side: const BorderSide(
                color: AppColor.primaryColor,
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
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.6,
                ),
                child:  SingleChildScrollView(
                  child:
                  BlocBuilder<CategoryManagementBloc, CategoryManagementState>(
                    builder: (context, state) {
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(height: 16),
                          Text(
                            "Đổi tên".toUpperCase(),
                            style: AppTextStyle.headerStyle,
                          ),
                          const SizedBox(height: 16),
                          MyTextField(controller: _categoryController),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Expanded(
                                child: MyButton(
                                  label: "Hủy",
                                  buttonColor: AppColor.alertColor,
                                  onTap: () {
                                    Navigator.of(context).pop();
                                  },
                                ),
                              ),
                              const SizedBox(width: 24.0),
                              Expanded(
                                child: MyButton(
                                  label: "Xác nhận",
                                  onTap: () {
                                    context.read<CategoryManagementBloc>().add(
                                      CategoryManagementEvent.rename(
                                        id: categoryId,
                                        name: _categoryController.text,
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
              ),),
          ),
        );
      },
    );
  }

  void _showDeleteCategoryDialog(
    BuildContext context,
    int categoryId,
    String categoryName,
    int isActive,
  ) async {
    final bloc = context.read<CategoryManagementBloc>();
    showDialog(
      context: context,
      builder: (context) {
        return BlocProvider.value(
          value: bloc,
          child: Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.0),
              side: const BorderSide(
                color: AppColor.primaryColor,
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
              child:
                  BlocBuilder<CategoryManagementBloc, CategoryManagementState>(
                builder: (context, state) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 16),
                      Text(
                        isActive == 1 ? "Vô hiệu hóa".toUpperCase() : "Mở khóa".toUpperCase(),
                        style: AppTextStyle.headerStyle,
                      ),
                      const SizedBox(height: 16),
                      isActive == 1 ? Text(
                        "Nếu bạn vô hiệu hóa danh mục ${categoryName.toUpperCase()}, toàn bộ các danh mục con cũng như các sản phẩm của danh mục này sẽ bị ẩn.",
                        style: AppTextStyle.contentStyle,
                      ) : Text(
                        "Khi bạn mở khóa danh mục ${categoryName.toUpperCase()}, toàn bộ các danh mục con cũng như các sản phẩm của danh mục này sẽ được hiển thị.",
                        style: AppTextStyle.contentStyle,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: MyButton(
                              label: "Hủy",
                              buttonColor: AppColor.alertColor,
                              onTap: () {
                                Navigator.of(context).pop();
                              },
                            ),
                          ),
                          const SizedBox(width: 24.0),
                          Expanded(
                            child: MyButton(
                              label: "Xác nhận",
                              onTap: () {
                                if (isActive == 1) {
                                  context.read<CategoryManagementBloc>().add(
                                        CategoryManagementEvent.unactivate(
                                          categoryId,
                                        ),
                                      );
                                } else {
                                  context.read<CategoryManagementBloc>().add(
                                        CategoryManagementEvent.activate(
                                          categoryId,
                                        ),
                                      );
                                }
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
}
