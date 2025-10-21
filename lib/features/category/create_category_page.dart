import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_text_field.dart';

import '../../core/constants/ui_values.dart';
import '../../widgets/my_dropdown_button.dart';
import 'bloc/category_bloc.dart';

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

    return BlocProvider(
      create: (context) =>
      CategoryBloc()..add(const CategoryEvent.getAllCategories()),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: AppColor.whiteColor,
        body: BlocListener<CategoryBloc, CategoryState>(
          listenWhen: (previous, current) =>
            current is Created || current is Error,
          listener: (context, state) {
            if (state is Created) {
              //Navigator.popUntil(context, (route) => route.isFirst);
              context.goNamed('add-attribute-to-category-page',
                pathParameters: {'id': state.categoryId.toString()},
              );
            }
            if (state is Error) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            }
          },
          child: Padding(
            padding: AppPadding.pageHorizontalPadding,
            child: BlocBuilder<CategoryBloc, CategoryState>(
              builder: (context, state) {
                final categories = state.categories ?? [];

                final selectedParentId = state.selectedParentId;

                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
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

                    /// Dropdown danh mục cha
                    MyDropdownButton<int>(
                      label: "Danh mục cha",
                      value: selectedParentId,
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text("Không có (danh mục gốc)"),
                        ),
                        ...categories.map(
                              (cat) => DropdownMenuItem(
                            value: cat.id,
                            child: Text(cat.name),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        context.read<CategoryBloc>().add(CategoryEvent.parentChanged(value));
                      },
                    ),
                    const SizedBox(height: 32.0),

                    /// Nút thêm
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
        ),
      ),
    );
  }
}
