import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/person/logic/attribute_management/attribute_management_bloc.dart';
import 'package:tekka_flutter_project/models/attribute/attribute_model.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_icon_button.dart';
import 'package:tekka_flutter_project/widgets/my_search_button.dart';
import 'package:tekka_flutter_project/widgets/my_text_field.dart';

class AttributeManagementPage extends StatefulWidget {
  const AttributeManagementPage({super.key});

  @override
  State<AttributeManagementPage> createState() =>
      _AttributeManagementPageState();
}

class _AttributeManagementPageState extends State<AttributeManagementPage> {
  final TextEditingController _searchController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: MyAppBar(
        actions: [
          IconButton(
            onPressed: () {
              _showAttributeDialog(context, null);
            },
            icon: const Icon(
              Icons.add,
              color: AppColor.primaryColor,
            ),
          ),
        ],
      ),
      body: Padding(
        padding: AppPadding.pageHorizontalPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Quản lý thuộc tính".toUpperCase(),
                style: AppTextStyle.headerStyle),
            const SizedBox(height: 24),
            MySearchField(
              hintText: "Tìm kiếm",
              controller: _searchController,
              onChanged: (value) {},
              onSubmit: (value) {
                context
                    .read<AttributeManagementBloc>()
                    .add(AttributeManagementEvent.search(value));
              },
            ),
            const SizedBox(height: 12),
            BlocConsumer<AttributeManagementBloc, AttributeManagementState>(
              listener: (context, state) {
                if (state is Loaded && state.message != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message!),
                    ),
                  );
                }

                if (state is Error) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.errorMessage),
                    ),
                  );
                }
              },
              builder: (context, state) {
                if (state is Initial) {
                  return const Expanded(
                    child: Center(
                        child: CircularProgressIndicator(
                      color: AppColor.primaryColor,
                    )),
                  );
                }
                return Expanded(
                  child: ListView.separated(
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 24),
                    shrinkWrap: true,
                    itemCount: state.attributeList.length,
                    itemBuilder: (context, index) {
                      final attribute = state.attributeList[index];
                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {},
                        child: Row(
                          children: [
                            Expanded(
                              flex: 4,
                              child: Text(attribute.name,
                                  style: AppTextStyle.contentStyle.copyWith(
                                      color: attribute.isActive == 1
                                          ? Colors.black
                                          : Colors.grey)),
                            ),
                            const Spacer(),
                            MyIconButton(
                              iconUrl: AppString.pencilIcon,
                              size: 24,
                              onTap: () {
                                _showAttributeDialog(context, attribute);
                              },
                            ),
                            const SizedBox(width: 24),
                            MyIconButton(
                              iconUrl: AppString.alertIcon,
                              size: 24,
                              onTap: () {
                                _showWarningDialog(context, attribute);
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _showAttributeDialog(
    BuildContext context,
    Attribute? attribute,
  ) async {
    final bloc = context.read<AttributeManagementBloc>();
    String initName = attribute?.name ?? "";
    final TextEditingController _nameController =
        TextEditingController(text: initName);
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
              child: BlocBuilder<AttributeManagementBloc,
                  AttributeManagementState>(
                builder: (context, state) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 16),
                      Text(
                        "Tạo thuộc tính".toUpperCase(),
                        style: AppTextStyle.headerStyle,
                      ),
                      const SizedBox(height: 16),
                      MyTextField(
                        controller: _nameController,
                        label: "Nhập tên thuộc tính:",
                      ),
                      const SizedBox(height: 16),
                      state.isLoading
                          ? const Center(child: CircularProgressIndicator(
                              color: AppColor.primaryColor,
                          ))
                          : Row(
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
                                      if (attribute != null) {
                                        context
                                            .read<AttributeManagementBloc>()
                                            .add(AttributeManagementEvent
                                                .updateAttribute(
                                              id: attribute.id,
                                              name: _nameController.text,
                                            ));
                                      } else {
                                        context
                                            .read<AttributeManagementBloc>()
                                            .add(AttributeManagementEvent
                                                .addAttribute(
                                                    _nameController.text));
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

  void _showWarningDialog(BuildContext context, Attribute attribute) async {
    final bloc = context.read<AttributeManagementBloc>();
    showDialog(
      context: context,
      builder: (dialogContext) => BlocProvider.value(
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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 16),
                Text(
                  attribute.isActive == 1
                      ? "Vô hiệu hóa".toUpperCase()
                      : "Mở khóa".toUpperCase(),
                  style: AppTextStyle.headerStyle,
                ),
                const SizedBox(height: 16),
                attribute.isActive == 1
                    ? Text(
                        "Bạn có chắc muốn vô hiệu hóa thuộc tính ${attribute.name.toUpperCase()}?",
                        style: AppTextStyle.contentStyle,
                      )
                    : Text(
                        "Bạn có chắc muốn mở khóa thuộc tính ${attribute.name.toUpperCase()}?",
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
                          if (attribute.isActive == 1) {
                            context.read<AttributeManagementBloc>().add(
                                  AttributeManagementEvent.updateAttribute(
                                    id: attribute.id,
                                    isActive: 0,
                                  ),
                                );
                          } else {
                            context.read<AttributeManagementBloc>().add(
                                  AttributeManagementEvent.updateAttribute(
                                    id: attribute.id,
                                    isActive: 1,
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
            ),
          ),
        ),
      ),
    );
  }
}
