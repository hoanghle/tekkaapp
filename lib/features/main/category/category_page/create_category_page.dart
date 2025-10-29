import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/widgets/my_back_header.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_text_field.dart';

import '../../../../core/constants/ui_values.dart';
import '../../../../widgets/my_dropdown_button.dart';
import '../bloc/category_bloc.dart';

class CreateCategoryPage extends StatefulWidget {
  const CreateCategoryPage({super.key});

  @override
  State<CreateCategoryPage> createState() => _CreateCategoryPageState();
}

class _CreateCategoryPageState extends State<CreateCategoryPage> {
  final TextEditingController _nameController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final Size myScreen = MediaQuery.of(context).size;
    return Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: AppColor.whiteColor,
        body: BlocListener<CategoryBloc, CategoryState>(
          listenWhen: (previous, current) => current is CreatedCategory || current is Error,
          listener: (context, state) {
            if (state is CreatedCategory) {
              final parentId = state.parentId ?? 0;
              context.goNamed(
                'add-attribute-to-category-page',
                pathParameters: {'id': state.categoryId.toString()},
                queryParameters: {'parentId': parentId.toString()},
              );
            }
            if (state is Error) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            }
          },
          child: Column(
            children: [
              const SizedBox(height: 20.0),
              const Align(
                alignment: Alignment.centerLeft,
                child: MyBackHeader(),
              ),

              Padding(
                padding: AppPadding.pageHorizontalPadding,
                child: BlocBuilder<CategoryBloc, CategoryState>(
                  builder: (context, state) {
                    if (state is Loading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final categories = state.categories ?? [];
                    final parentCats = state.parentCategories ?? [];
                    final selectedParentId = state.selectedParentId;

                    return Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 10.0),
                        Text(
                          "Thêm danh mục".toUpperCase(),
                          style: AppTextStyle.montStyle.copyWith(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColor.blackColor,
                          ),
                        ),
                        const SizedBox(height: 32.0),
                        MyTextField(
                          controller: _nameController,
                          label: "Nhập tên danh mục",
                          keyBoardType: TextInputType.text,
                          errorText: state.nameError,
                        ),
                        const SizedBox(height: 24.0),
                        MyDropdownButton<int>(
                          label: "Danh mục cha",
                          value: selectedParentId,
                          items: [
                            const DropdownMenuItem(
                              value: null,
                              child: Text("Không có (danh mục gốc)"),
                            ),
                            ...parentCats.map(
                                  (cat) => DropdownMenuItem(
                                value: cat.id,
                                child: Text(cat.name),
                              ),
                            ),
                          ],
                          onChanged: (value) {
                            context.read<CategoryBloc>().add(
                              CategoryEvent.parentChanged(value),
                            );
                          },
                        ),
                        const SizedBox(height: 32.0),
                        MyButton(
                          width: myScreen.width * 0.45,
                          label: "Thêm",
                          onTap: () {
                            context.read<CategoryBloc>().add(
                              CategoryEvent.createCategory(
                                name: _nameController.text,
                                parentId: selectedParentId,
                              ),
                            );
                          },
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
  }
}
