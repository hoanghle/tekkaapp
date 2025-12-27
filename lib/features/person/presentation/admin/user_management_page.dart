import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/person/logic/user_management/user_management_bloc.dart';
import 'package:tekka_flutter_project/models/role/user_role.dart';
import 'package:tekka_flutter_project/models/user/user_model.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_icon_button.dart';
import 'package:tekka_flutter_project/widgets/my_search_button.dart';

class UserManagementPage extends StatefulWidget {
  const UserManagementPage({super.key});

  @override
  State<UserManagementPage> createState() => _UserManagementPageState();
}

class _UserManagementPageState extends State<UserManagementPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: const MyAppBar(),
      body: Padding(
        padding: AppPadding.pageHorizontalPadding,
        child: BlocListener<UserManagementBloc, UserManagementState>(
          listener: (context, state) {
            if (state is Loaded && state.message != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message!)),
              );
            }
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Quản lý người dùng".toUpperCase(),
                style: AppTextStyle.headerStyle,
              ),
              const SizedBox(height: 24),
              MySearchField(
                hintText: "Tìm kiếm",
                controller: _searchController,
                onChanged: (value) {},
                onSubmit: (value) {
                  context
                      .read<UserManagementBloc>()
                      .add(UserManagementEvent.getUsers(query: value));
                },
              ),
              const SizedBox(height: 12),
              BlocBuilder<UserManagementBloc, UserManagementState>(
                  builder: (context, state) {
                if (state is Initial || state is Loading) {
                  return const Expanded(
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColor.primaryColor,
                      ),
                    ),
                  );
                }
                return Expanded(
                  child: ListView.separated(
                    itemBuilder: (context, value) {
                      final User user = state.users[value];
                      return GestureDetector(
                        onTap: () {
                          context.pushNamed('profile-page', extra: user);
                        },
                        child: Row(
                          children: [
                            Image.asset(
                              AppString.userDefaultAvatar,
                              width: 50,
                              height: 50,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              flex: 5,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "ID: ${user.id}",
                                    style: AppTextStyle.contentStyle.copyWith(
                                      color: user.isActive == 1
                                          ? AppColor.blackColor
                                          : AppColor.greyD9Color,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Tên: ${user.username}",
                                    style: AppTextStyle.contentStyle.copyWith(
                                      color: user.isActive == 1
                                          ? AppColor.blackColor
                                          : AppColor.greyD9Color,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Role: ${user.role.label}",
                                    style: AppTextStyle.contentStyle.copyWith(
                                      color: user.isActive == 1
                                          ? AppColor.blackColor
                                          : AppColor.greyD9Color,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            MyIconButton(
                              iconUrl: AppString.pencilIcon,
                              onTap: () {
                                _showRoleDialog(context, user);
                              },
                            ),
                            const SizedBox(width: 16),
                            MyIconButton(
                              iconUrl: AppString.alertIcon,
                              onTap: () {
                                _showWarningDialog(context, user);
                              },
                            ),
                          ],
                        ),
                      );
                    },
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 24),
                    itemCount: state.users.length,
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  void _showWarningDialog(BuildContext context, User user) {
    final bloc = context.read<UserManagementBloc>();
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
              child: BlocBuilder<UserManagementBloc, UserManagementState>(
                builder: (context, state) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Align(
                        alignment: Alignment.topRight,
                        child: IconButton(
                          icon: const Icon(Icons.close,
                              color: AppColor.primaryColor),
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                        ),
                      ),
                      Center(
                        child: Text(
                          "CẢNH BÁO",
                          style: AppTextStyle.contentStyle.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColor.primaryColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20.0),
                      Text(
                        user.isActive == 1
                            ? "Bạn có chắc muốn vô hiệu hóa tài khoản này?"
                            : "Bạn có muốn mở khóa tài khoản này?",
                        style: AppTextStyle.contentStyle,
                      ),
                      Text(
                        user.username,
                        style: AppTextStyle.contentStyle.copyWith(
                          color: AppColor.primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 24.0),
                      Row(
                        children: [
                          Expanded(
                            child: MyButton(
                              label: "Đồng ý",
                              onTap: () {
                                if (user.isActive == 1) {
                                  context.read<UserManagementBloc>().add(
                                      UserManagementEvent.unactivateUser(
                                          user.id));
                                } else {
                                  context.read<UserManagementBloc>().add(
                                      UserManagementEvent.activateUser(
                                          user.id));
                                }
                                Navigator.of(context).pop();
                              },
                            ),
                          ),
                          const SizedBox(width: 8.0),
                          Expanded(
                            child: MyButton(
                              label: "Đóng",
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
      },
    );
  }

  void _showRoleDialog(BuildContext context, User user) {
    final bloc = context.read<UserManagementBloc>();
    const roles = UserRole.values;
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
              child: BlocBuilder<UserManagementBloc, UserManagementState>(
                builder: (context, state) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Align(
                        alignment: Alignment.topRight,
                        child: IconButton(
                          icon: const Icon(Icons.close,
                              color: AppColor.primaryColor),
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                        ),
                      ),
                      Center(
                        child: Text(
                          "Cập nhật vai trò".toUpperCase(),
                          style: AppTextStyle.contentStyle.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColor.primaryColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20.0),
                      Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Người dùng: ",
                              style: AppTextStyle.contentStyle.copyWith(
                                fontSize: 14,
                                color: AppColor.blackColor,
                              ),
                            ),
                            Text(
                              user.username,
                              style: AppTextStyle.contentStyle.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColor.primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20.0),
                      DropdownButtonFormField(
                        dropdownColor: Colors.white,
                        decoration: const InputDecoration(
                          isDense: true,
                          enabledBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.all(Radius.circular(8.0)),
                            borderSide: BorderSide(
                              color: AppColor.greyBorderColor,
                              width: 1.0,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.all(Radius.circular(8.0)),
                            borderSide: BorderSide(
                              color: AppColor.primaryColor,
                              width: 1.0,
                            ),
                          ),
                        ),
                        value: user.role,
                        items: roles
                            .map(
                              (e) => DropdownMenuItem(
                                value: e,
                                child: Text(e.label),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            context.read<UserManagementBloc>().add(
                                  UserManagementEvent.chooseRole(
                                    value.id,
                                  ),
                                );
                          }
                        },
                      ),
                      const SizedBox(height: 20.0),
                      MyButton(
                        label: "Lưu",
                        onTap: () {
                          if (state.selectedRoleId != null) {
                            context.read<UserManagementBloc>().add(
                                UserManagementEvent.changeRole(
                                    user.id, state.selectedRoleId!));
                          }
                          Navigator.of(context).pop();
                        },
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
