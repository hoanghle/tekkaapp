import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/person/logic/noti_management/noti_management_bloc.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';
import 'package:tekka_flutter_project/widgets/my_area_text_field.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/noti_item.dart';

class NotiManagementPage extends StatefulWidget {
  const NotiManagementPage({super.key});

  @override
  State<NotiManagementPage> createState() => _NotiManagementPageState();
}

class _NotiManagementPageState extends State<NotiManagementPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MyAppBar(
        actions: [
          IconButton(
            onPressed: () {
              _showAddNotiDialog(context);
            },
            icon: const Icon(
              Icons.add,
              color: AppColor.primaryColor,
            ),
          ),
        ],
      ),
      backgroundColor: AppColor.whiteColor,
      body: Padding(
        padding: AppPadding.pageHorizontalPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Quản lý thông báo".toUpperCase(),
              style: AppTextStyle.headerStyle,
            ),
            const SizedBox(height: 24),
            BlocBuilder<NotiManagementBloc, NotiManagementState>(
              builder: (context, state) {
                return Expanded(
                  child: ListView.separated(
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 16),
                    shrinkWrap: true,
                    itemCount: state.notiList.length,
                    itemBuilder: (context, index) {
                      final noti = state.notiList[index];
                      return NotiItem(
                        title: noti.title,
                        content: noti.body,
                        isRead: true,
                        isGlobalNoti: noti.isGlobal,
                        data: noti.notiData,
                        createdAt: DateTime.tryParse(noti.createdAt),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAddNotiDialog(BuildContext context) async {
    final bloc = context.read<NotiManagementBloc>();
    final TextEditingController titleController = TextEditingController();
    final TextEditingController contentController = TextEditingController();
    final int userListCount = bloc.state.selectedUserIds.length;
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
                child: BlocBuilder<NotiManagementBloc, NotiManagementState>(
                  builder: (context, state) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 16),
                        Center(
                          child: Text(
                            "Tạo thông báo hệ thống".toUpperCase(),
                            style: AppTextStyle.headerStyle,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 16),
                        MyAreaTextField(
                          controller: titleController,
                          label: "Nhập tiêu đề:",
                          maxLines: 2,
                        ),
                        const SizedBox(height: 8),
                        MyAreaTextField(
                          controller: contentController,
                          label: "Nhập nội dung:",
                          maxLines: 5,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Checkbox(
                              value: state.isSendAllUser,
                              checkColor: AppColor.whiteColor,
                              activeColor: AppColor.primaryColor,
                              onChanged: (value) {
                                bloc.add(NotiManagementEvent.checkSendAllUser(
                                    value ?? true));
                              },
                            ),
                            const Text(
                              "Gửi đến tất cả người dùng",
                              style: AppTextStyle.contentStyle,
                            ),
                          ],
                        ),
                        if (state.isSendAllUser == false)
                          GestureDetector(
                            onTap: () {},
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 14, horizontal: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(100),
                                border:
                                    Border.all(color: AppColor.greyBorderColor),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    userListCount > 0
                                        ? "Đã chọn $userListCount thuộc tính"
                                        : "Chọn danh sách người dùng",
                                    style: AppTextStyle.montStyle.copyWith(
                                      color:
                                          AppColor.blackColor.withOpacity(0.8),
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right,
                                      color: AppColor.primaryColor),
                                ],
                              ),
                            ),
                          ),
                        const SizedBox(height: 16),
                        state.isLoading
                            ? const Center(child: CircularProgressIndicator())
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
        });
  }
}
