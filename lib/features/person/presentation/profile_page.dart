import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/person/logic/user_management/user_management_bloc.dart';
import 'package:tekka_flutter_project/models/user/user_model.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_text_field.dart';

class ProfilePage extends StatefulWidget {
  final User currentUser;
  final bool isAdminAccess;
  const ProfilePage({
    super.key,
    required this.currentUser,
    required this.isAdminAccess,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  int genderPick = 1;
  @override
  Widget build(BuildContext context) {
    final Size myScreen = MediaQuery.of(context).size;
    return BlocProvider(
      create: (context) => UserManagementBloc()
        ..add(UserManagementEvent.started(widget.currentUser)),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: AppColor.whiteColor,
        appBar: const MyAppBar(),
        body: BlocListener<UserManagementBloc, UserManagementState>(
          listener: (context, state) {
            if (state is Loaded && state.message != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message!)),
              );
            }

            if (state is Error) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            }
          },
          child: SingleChildScrollView(
            child: Padding(
              padding: AppPadding.pageHorizontalPadding,
              child: BlocBuilder<UserManagementBloc, UserManagementState>(
                builder: (context, state) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Hồ sơ người dùng".toUpperCase(),
                        style: AppTextStyle.headerStyle,
                      ),
                      const SizedBox(height: 8.0),
                      Center(
                        child: Image.asset(
                          AppString.userDefaultAvatar,
                          width: 100,
                          height: 100,
                        ),
                      ),
                      const SizedBox(height: 16.0),
                      MyTextField(
                        controller: _nameController,
                        label: "Họ và tên",
                        hintText: widget.currentUser.username,
                        errorText: state.userNameError,
                        isReadOnly: widget.isAdminAccess,
                      ),
                      const SizedBox(height: 24.0),
                      MyTextField(
                        label: "Email",
                        hintText: widget.currentUser.email,
                        isReadOnly: true,
                      ),
                      const SizedBox(height: 24.0),
                      MyTextField(
                        controller: _phoneController,
                        label: "Số điện thoại",
                        hintText: widget.currentUser.phoneNumber,
                        errorText: state.phoneNumberError,
                        isReadOnly: widget.isAdminAccess,
                      ),
                      const SizedBox(height: 16.0),
                      RadioTheme(
                        data: RadioThemeData(
                          fillColor: WidgetStateProperty.resolveWith<Color>(
                            (states) {
                              if (states.contains(WidgetState.selected)) {
                                return AppColor.primaryColor;
                              }
                              return Colors.grey;
                            },
                          ),
                        ),
                        child: Row(
                          children: [
                            Radio<int>(
                              value: 1,
                              groupValue: state.selectedGender,
                              onChanged: (value) {
                                if (!widget.isAdminAccess) {
                                  context.read<UserManagementBloc>().add(
                                        const UserManagementEvent.changeGender(
                                            1),
                                      );
                                }
                              },
                            ),
                            const Text('Nam'),
                            const SizedBox(width: 16),
                            Radio<int>(
                              value: 0,
                              groupValue: state.selectedGender,
                              onChanged: (value) {
                                if (!widget.isAdminAccess) {
                                  context.read<UserManagementBloc>().add(
                                        const UserManagementEvent.changeGender(
                                            0),
                                      );
                                }
                              },
                            ),
                            const Text('Nữ'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      state.isLoading == false
                          ? Center(
                              child: MyButton(
                                width: myScreen.width * 0.5,
                                label: "Lưu",
                                isDisabled: widget.isAdminAccess,
                                onTap: () {
                                  context.read<UserManagementBloc>().add(
                                        UserManagementEvent.updateProfile(
                                          userId: widget.currentUser.id,
                                          userName: _nameController.text.isEmpty
                                              ? widget.currentUser.username
                                              : _nameController.text,
                                          phoneNumber: _phoneController
                                                  .text.isEmpty
                                              ? widget.currentUser.phoneNumber
                                              : _phoneController.text,
                                          gender: state.selectedGender,
                                        ),
                                      );
                                },
                              ),
                            )
                          : const Center(
                              child: CircularProgressIndicator(
                                color: AppColor.primaryColor,
                              ),
                            )
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
