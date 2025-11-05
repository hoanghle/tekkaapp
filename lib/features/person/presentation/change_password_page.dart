import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/person/logic/change_password/change_password_bloc.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_text_field.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final TextEditingController _oldPassword = TextEditingController();
  final TextEditingController _newPassword = TextEditingController();
  final TextEditingController _confirmPassword = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    return BlocProvider(
      create: (context) => ChangePasswordBloc(),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: AppColor.whiteColor,
        appBar: const MyAppBar(),
        body: BlocListener<ChangePasswordBloc, ChangePasswordState>(
          listener: (context, state) {
            if (state is Error) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            }

            if (state is Loaded && state.message != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message!)),
              );
            }
          },
          child: Padding(
            padding: AppPadding.pageHorizontalPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Đổi mật khẩu".toUpperCase(),
                  style: AppTextStyle.headerStyle,
                ),
                const SizedBox(height: 32),
                BlocBuilder<ChangePasswordBloc, ChangePasswordState>(
                  builder: (context, state) {
                    return Column(
                      children: [
                        MyTextField(
                          controller: _oldPassword,
                          label: "Mật khẩu cũ",
                          isPassword: true,
                          errorText: state.oldPasswordError,
                        ),
                        const SizedBox(height: AppValue.defaultSpacing),
                        MyTextField(
                          controller: _newPassword,
                          label: "Mật khẩu mới",
                          isPassword: true,
                          errorText: state.newPasswordError,
                        ),
                        const SizedBox(height: AppValue.defaultSpacing),
                        MyTextField(
                          controller: _confirmPassword,
                          label: "Xác nhận mật khẩu",
                          isPassword: true,
                          errorText: state.confirmPasswordError,
                        ),
                        const SizedBox(height: 64),
                        state is! Loading
                            ? Center(
                                child: MyButton(
                                  width: size.width * 0.4,
                                  label: "Đổi mật khẩu",
                                  onTap: () {
                                    context.read<ChangePasswordBloc>().add(
                                          ChangePasswordEvent.changePassword(
                                            oldPassword: _oldPassword.text,
                                            newPassword: _newPassword.text,
                                            confirmPassword:
                                                _confirmPassword.text,
                                          ),
                                        );
                                  },
                                ),
                              )
                            : const Center(
                                child: CircularProgressIndicator(
                                  color: AppColor.primaryColor,
                                ),
                              ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
