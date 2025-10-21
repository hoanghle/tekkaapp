import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/widgets/my_select_button.dart';

import '../../widgets/my_button.dart';
import '../../widgets/my_search_button.dart';
import 'bloc/category_bloc.dart';

class AddAttributeToCategoryPage extends StatefulWidget {
  final int categoryId;

  const AddAttributeToCategoryPage({
    super.key,
    required this.categoryId,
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
    return BlocProvider(
      create: (context) =>
      CategoryBloc()..add(const CategoryEvent.getAllAttributes()),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: AppColor.whiteColor,
        body: BlocListener<CategoryBloc, CategoryState>(
          listenWhen: (previous, current) =>
          current is Success || current is Error,
          listener: (context, state) {
            if (state is Success) {
              context.goNamed('home-page');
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
                if (state is Loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is LoadedAttributes) {
                  final selectedIds = state.selectedAttributeIds;

                  final filteredAttributes = state.attributes
                      .where((attribute) => attribute.name
                      .toLowerCase()
                      .contains(state.searchQuery.toLowerCase()))
                      .toList();

                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Column(
                          children: [
                            Text(
                              "Thêm thông số danh mục".toUpperCase(),
                              style: AppTextStyle.montStyle.copyWith(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppColor.blackColor,
                              ),
                            ),
                            const SizedBox(height: 20),
                            MySearchField(
                              hintText: 'Tìm kiếm thuộc tính...',
                              controller: _searchController,
                              onChanged: (query) {
                                context.read<CategoryBloc>().add(
                                  CategoryEvent.searchAttributes(query),
                                );
                              },
                              margin: const EdgeInsets.only(bottom: 8),
                            ),
                          ],
                        ),
                      ),

                      Expanded(
                        child: ListView.builder(
                          itemCount: filteredAttributes.length,
                          itemBuilder: (context, index) {
                            final attribute = filteredAttributes[index];
                            final bool isSelected =
                            selectedIds.contains(attribute.id);
                            return MySelectButton(
                              label: attribute.name,
                              isSelected: isSelected,
                              onTap: () {
                                context.read<CategoryBloc>().add(
                                  CategoryEvent.attributeToggled(
                                      attribute.id),
                                );
                              },
                            );
                          },
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: MyButton(
                          label: "Xác nhận",
                          width: myScreen.width * 0.45,
                          onTap: () {
                            final selectedIds = (context
                                .read<CategoryBloc>()
                                .state as LoadedAttributes)
                                .selectedAttributeIds;
                            for (final id in selectedIds) {
                              context.read<CategoryBloc>().add(
                                CategoryEvent.addAttributeToCategory(
                                  categoryId: widget.categoryId,
                                  attributeId: id,
                                ),
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  );
                }
                return const Center(
                  child: CircularProgressIndicator(),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}