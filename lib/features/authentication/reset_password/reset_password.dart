import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/authentication/reset_password/bloc/reset_password_bloc.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_text_field.dart';

class ResetPasswordPage extends StatefulWidget {
  final String email;
  const ResetPasswordPage({
    super.key,
    required this.email,
  });

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmedPasswordController =
      TextEditingController();
  @override
  Widget build(BuildContext context) {
    final Size myScreen = MediaQuery.of(context).size;
    return BlocProvider(
      create: (context) => ResetPasswordBloc(),
      child: BlocListener<ResetPasswordBloc, ResetPasswordState>(
        listener: (context, state) {
          if (state is Success) {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Thay đổi mật khẩu thành công")),
            );
            context.goNamed('login-page');
          }

          if (state is Loading) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (context) => WillPopScope(
                onWillPop: () async => false,
                child: const Center(
                  child: CircularProgressIndicator(
                    color: AppColor.primaryColor,
                  ),
                ),
              ),
            );
          }

          if (state is Error) {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        child: Scaffold(
          backgroundColor: AppColor.whiteColor,
          body: Padding(
            padding: AppPadding.pageHorizontalPadding,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                  ),
                  child: Image.asset(AppString.logoApp),
                ),
                const SizedBox(height: 8),
                Text(
                  "Đặt lại mật khẩu".toUpperCase(),
                  style: AppTextStyle.montStyle.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColor.blackColor,
                  ),
                ),
                const SizedBox(height: 32),
                BlocBuilder<ResetPasswordBloc, ResetPasswordState>(
                  builder: (context, state) {
                    return Column(
                      children: [
                        MyTextField(
                          controller: _passwordController,
                          label: "Mật khẩu:",
                          keyBoardType: TextInputType.text,
                          isPassword: true,
                          errorText:
                              (state is Loaded) ? state.passwordError : null,
                        ),
                        const SizedBox(height: 24.0),
                        MyTextField(
                          controller: _confirmedPasswordController,
                          label: "Xác nhận mật khẩu:",
                          keyBoardType: TextInputType.text,
                          isPassword: true,
                          errorText: (state is Loaded)
                              ? state.confirmPasswordError
                              : null,
                        ),
                        const SizedBox(height: 32.0),
                        MyButton(
                          width: myScreen.width * 0.5,
                          label: "Đặt lại mật khẩu",
                          onTap: () {
                            context.read<ResetPasswordBloc>().add(
                                  ResetPasswordEvent.resetPassword(
                                    email: widget.email,
                                    newPassword: _passwordController.text,
                                    confirmedPassword:
                                        _confirmedPasswordController.text,
                                  ),
                                );
                          },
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
