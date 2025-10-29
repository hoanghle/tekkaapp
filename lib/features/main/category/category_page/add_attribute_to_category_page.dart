import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/widgets/my_select_button.dart';

import '../../../../widgets/my_back_header.dart';
import '../../../../widgets/my_button.dart';
import '../../../../widgets/my_search_button.dart';
import '../bloc/category_bloc.dart';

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

    return Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: AppColor.whiteColor,
        body: BlocListener<CategoryBloc, CategoryState>(
          listenWhen: (previous, current) => current is Success || current is Error,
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
          child: Column(
            children: [
              const SizedBox(height: 20.0),
              const Align(
                alignment: Alignment.centerLeft,
                child: MyBackHeader(backToRoute: 'create-category-page'),
              ),
              const SizedBox(height: 10.0),
              Text(
                "Thêm thông số danh mục".toUpperCase(),
                style: AppTextStyle.montStyle.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColor.blackColor,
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
                    
                    return const Center(child: CircularProgressIndicator());
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0, top: 8.0),
                child: MyButton(
                  label: "Xác nhận",
                  width: myScreen.width * 0.45,
                  onTap: () {
                    final state = context.read<CategoryBloc>().state;
                    if (state is LoadedAttributes) {
                      for (final id in state.selectedAttributeIds) {
                        context.read<CategoryBloc>().add(
                          CategoryEvent.addAttributeToCategory(
                            categoryId: widget.categoryId,
                            attributeId: id,
                          ),
                        );
                      }
                    }
                  },
                ),
              ),
              const SizedBox(height: 20),

            ],
          ),
        ),

    );
  }
}