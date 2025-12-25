import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/person/logic/noti_management/noti_management_bloc.dart';
import 'package:tekka_flutter_project/models/noti/notification.dart' as my_noti;
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';
import 'package:tekka_flutter_project/widgets/my_area_text_field.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_search_button.dart';
import 'package:tekka_flutter_project/widgets/my_text_field.dart';
import 'package:tekka_flutter_project/widgets/noti_item.dart';

class NotiManagementPage extends StatefulWidget {
  const NotiManagementPage({super.key});

  @override
  State<NotiManagementPage> createState() => _NotiManagementPageState();
}

class _NotiManagementPageState extends State<NotiManagementPage> {
  final TextEditingController _searchController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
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
      body: BlocConsumer<NotiManagementBloc, NotiManagementState>(
        listener: (context, state) {
          if (state.isSuccess) {
            Navigator.of(context).pop();
          }

          if (state.message != null && state.message!.isNotEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message!),
              ),
            );
          }

          if (state is Error && state.errorMessage.isNotEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage),
              ),
            );
          }
        },
        builder: (context, state) {
          return Padding(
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
                  return Column(
                    children: [
                      MySearchField(
                        hintText: "Tìm kiếm",
                        controller: _searchController,
                        onChanged: (value) {
                          context
                              .read<NotiManagementBloc>()
                              .add(NotiManagementEvent.loadSystemNotis(
                                search: value,
                              ));
                        },
                      ),
                      const SizedBox(height: 10),
                    ],
                  );
                }),
                Expanded(
                  child: BlocBuilder<NotiManagementBloc, NotiManagementState>(
                    builder: (context, state) {
                      if (state is Loaded) {
                        if (state.notiList.isEmpty) {
                          return const Center(
                            child: Text("Không có thông báo nào."),
                          );
                        } else {
                          return Column(
                            children: [
                              Expanded(
                                child: ListView.separated(
                                  separatorBuilder: (context, index) =>
                                      const SizedBox(height: 16),
                                  itemCount: state.notiList.length,
                                  itemBuilder: (context, index) {
                                    final my_noti.Notification noti =
                                        state.notiList[index];
                                    return NotiItem(
                                      title: noti.title,
                                      content: noti.body,
                                      isRead: true,
                                      isGlobalNoti: noti.isGlobal,
                                      data: noti.notiData,
                                      createdAt: noti.createdAt,
                                      isAdminSystemNoti: true,
                                      isActive: noti.isActive,
                                      onLockTap: () {
                                        _showWarningDialog(
                                          context,
                                          noti.id,
                                          noti.isActive,
                                        );
                                      },
                                    );
                                  },
                                ),
                              ),
                            ],
                          );
                        }
                      }
                      return const Center(
                        child: CircularProgressIndicator(
                            color: AppColor.primaryColor),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showAddNotiDialog(BuildContext context) async {
    final bloc = context.read<NotiManagementBloc>();
    final TextEditingController titleController = TextEditingController();
    final TextEditingController contentController = TextEditingController();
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
                          errorText: state.titleError,
                        ),
                        const SizedBox(height: 8),
                        MyAreaTextField(
                          controller: contentController,
                          label: "Nhập nội dung:",
                          maxLines: 5,
                          errorText: state.contentError,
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
                            onTap: () {
                              final bloc = context.read<NotiManagementBloc>();
                              final extra = {
                                'selectedUserIds': bloc.state.selectedUserIds,
                                'bloc': bloc,
                              };
                              context.pushNamed('add-users-for-noti-page',
                                  extra: extra);
                            },
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 14, horizontal: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(100),
                                border: Border.all(
                                  color: state.recipientError != null
                                      ? AppColor.alertColor
                                      : AppColor.greyBorderColor,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    state.selectedUserIds.isNotEmpty
                                        ? "Đã chọn ${state.selectedUserIds.length} người dùng"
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
                        if (state.recipientError != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4.0, left: 10),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                state.recipientError!,
                                style: const TextStyle(
                                  color: AppColor.alertColor,
                                  fontSize: 12.0,
                                ),
                              ),
                            ),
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
                                        bloc.add(const NotiManagementEvent
                                            .clearError());
                                        Navigator.of(context).pop();
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 24.0),
                                  Expanded(
                                    child: MyButton(
                                      label: "Xác nhận",
                                      onTap: () {
                                        bloc.add(NotiManagementEvent.createNoti(
                                          title: titleController.text,
                                          content: contentController.text,
                                          isSendAllUser: state.isSendAllUser,
                                          recipientIds: state.selectedUserIds,
                                        ));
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

  void _showWarningDialog(BuildContext context, int notiId, bool isActive) {
    final bloc = context.read<NotiManagementBloc>();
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
                  isActive == true
                      ? "Vô hiệu hóa".toUpperCase()
                      : "Mở khóa".toUpperCase(),
                  style: AppTextStyle.headerStyle,
                ),
                const SizedBox(height: 16),
                isActive == true
                    ? const Text(
                        "Bạn có chắc muốn vô hiệu hóa thông báo này không?",
                        style: AppTextStyle.contentStyle,
                      )
                    : const Text(
                        "Bạn có chắc muốn mở khóa thông báo này không?",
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
                          if (isActive == true) {
                            context.read<NotiManagementBloc>().add(
                                  NotiManagementEvent.updateNotiStatus(
                                    notiId: notiId,
                                    isActive: false,
                                  ),
                                );
                          } else {
                            context.read<NotiManagementBloc>().add(
                                  NotiManagementEvent.updateNotiStatus(
                                    notiId: notiId,
                                    isActive: true,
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
