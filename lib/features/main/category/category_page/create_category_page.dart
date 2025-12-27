import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_text_field.dart';

import '../../../../core/constants/ui_values.dart';
import '../../../../widgets/my_app_bar.dart';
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
  void initState() {
    super.initState();
    print('>>> CreateCategoryPage initState called');
    // Load categories when entering page and restore text from Bloc state
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print('>>> CreateCategoryPage postFrameCallback');
      final bloc = context.read<CategoryBloc>();
      final state = bloc.state;
      print('>>> Current state type: ${state.runtimeType}');
      print('>>> tempCategoryName: ${state.tempCategoryName}');
      print('>>> tempCategoryParentId: ${state.tempCategoryParentId}');
      print('>>> parentCategories count: ${state.parentCategories?.length ?? 0}');
      
      // Restore category name from temp state if returning from page 2
      if (state.tempCategoryName != null && state.tempCategoryName!.isNotEmpty) {
        print('>>> Restoring name: ${state.tempCategoryName}');
        _nameController.text = state.tempCategoryName!;
      }
      
      // Restore selected parent category if returning from page 2
      if (state is LoadedAttributes && state.tempCategoryParentId != null) {
        print('>>> Restoring parentId: ${state.tempCategoryParentId}');
        bloc.add(CategoryEvent.parentChanged(state.tempCategoryParentId));
      }
      
      // Always load categories if empty
      final categories = state.parentCategories ?? [];
      print('>>> Categories empty? ${categories.isEmpty}');
      if (categories.isEmpty) {
        print('>>> Dispatching getAllCategories');
        bloc.add(const CategoryEvent.getAllCategories());
      } else {
        print('>>> Categories already loaded, count: ${categories.length}');
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size myScreen = MediaQuery.of(context).size;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColor.whiteColor,
      appBar: const MyAppBar(),
      body: BlocListener<CategoryBloc, CategoryState>(
        listenWhen: (previous, current) =>
            (previous is! LoadedAttributes && current is LoadedAttributes) ||
            current is Error,
        listener: (context, state) {
          if (state is LoadedAttributes) {
            // Navigate to page 2 after attributes are loaded
            context.push('/category/add-attribute');
          }
          if (state is Error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        child: Column(
          children: [
            Padding(
              padding: AppPadding.pageHorizontalPadding,
              child: BlocBuilder<CategoryBloc, CategoryState>(
                builder: (context, state) {
                  final count = state.categories?.length ?? 0;
                  print(">>> BUILD CreateCategoryPage – categories count: $count");
                  
                  // Restore text from tempCategoryName when returning from page 2
                  if (state is LoadedAttributes && state.tempCategoryName != null) {
                    if (_nameController.text != state.tempCategoryName) {
                      _nameController.text = state.tempCategoryName!;
                      print(">>> Restored name in build: ${state.tempCategoryName}");
                    }
                  }
                  
                  if (state is Loading) {
                    return const Center(child: CircularProgressIndicator(
                      color: AppColor.primaryColor,
                    ));
                  }

                  final parentCats = state.parentCategories ?? [];
                  // Use tempCategoryParentId if available (when returning from page 2)
                  final selectedParentId = state is LoadedAttributes && state.tempCategoryParentId != null
                      ? state.tempCategoryParentId
                      : state.selectedParentId;
                  
                  if (state is LoadedAttributes && state.tempCategoryParentId != null) {
                    print(">>> Using tempCategoryParentId: ${state.tempCategoryParentId}");
                  }

                  return Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Thêm danh mục".toUpperCase(),
                        style: AppTextStyle.headerStyle,
                      ),
                      const SizedBox(height: 24.0),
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
                          DropdownMenuItem(
                            value: null,
                            child: Text(
                              "Không có (danh mục gốc)",
                              style: AppTextStyle.contentStyle.copyWith(
                                color: Colors.grey,
                              ),
                            ),
                          ),
                          ...parentCats.map(
                            (cat) => DropdownMenuItem(
                              value: cat.id,
                              child: Text(cat.name,
                                  style: AppTextStyle.contentStyle),
                            ),
                          ),
                        ],
                        onChanged: (value) {
                          context
                              .read<CategoryBloc>()
                              .add(CategoryEvent.parentChanged(value));
                        },
                      ),
                      const SizedBox(height: 64.0),
                      Center(
                        child: MyButton(
                          width: myScreen.width * 0.45,
                          label: "Tiếp theo",
                          onTap: () {
                            // Save temp data and load attributes; navigate on LoadedAttributes
                            context.read<CategoryBloc>().add(
                                  CategoryEvent.saveTempCategoryInfo(
                                    name: _nameController.text,
                                    parentId: selectedParentId,
                                  ),
                                );
                          },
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
    );
  }
}
