import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/person/logic/noti_management/noti_management_bloc.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';

class AddUsersToNotiPage extends StatefulWidget {
  final List<int>? selectedUserIds;
  const AddUsersToNotiPage({
    super.key,
    this.selectedUserIds,
  });

  @override
  State<AddUsersToNotiPage> createState() => _AddUsersToNotiPageState();
}

class _AddUsersToNotiPageState extends State<AddUsersToNotiPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: const MyAppBar(),
      body: Padding(
        padding: AppPadding.pageHorizontalPadding,
        child: Column(
          children: [
            Text(
              "Thêm người nhận thông báo".toUpperCase(),
              style: AppTextStyle.headerStyle,
            ),
            const SizedBox(height: 24),
            BlocBuilder<NotiManagementBloc, NotiManagementState>(
              builder: (context, state) {
                if (state is Loaded) {
                  if (state.allUsers.isEmpty) {
                    return const Center(
                      child: Text("Không có người dùng nào."),
                    );
                  } else {
                    return Expanded(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: state.allUsers.length,
                        itemBuilder: (context, index) {
                          final user = state.allUsers[index];
                          final isSelected =
                              state.selectedUserIds.contains(user.id);
                          return ListTile(
                            title: Text(user.username),
                            subtitle: Text(user.email),
                            leading: isSelected
                                ? const Icon(Icons.check_box,
                                    color: AppColor.primaryColor)
                                : const Icon(Icons.check_box_outline_blank),
                            onTap: () {
                              List<int> updatedSelectedUserIds =
                                  List.from(state.selectedUserIds);
                              if (isSelected) {
                                updatedSelectedUserIds.remove(user.id);
                              } else {
                                updatedSelectedUserIds.add(user.id);
                              }
                              context.read<NotiManagementBloc>().add(
                                  NotiManagementEvent
                                      .updateNewSelectedUserIdsList(
                                          selectedUserIds:
                                              updatedSelectedUserIds));
                            },
                          );
                        },
                      ),
                    );
                  }
                }
                return const Center(
                  child:
                      CircularProgressIndicator(color: AppColor.primaryColor),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
