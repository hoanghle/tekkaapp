import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/authentication/forget_password/bloc/forget_password_bloc.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_text_field.dart';

class ForgetPasswordPage extends StatefulWidget {
  const ForgetPasswordPage({super.key});

  @override
  State<ForgetPasswordPage> createState() => _ForgetPasswordPageState();
}

class _ForgetPasswordPageState extends State<ForgetPasswordPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final Size myScreen = MediaQuery.of(context).size;
    return BlocProvider(
      create: (context) => ForgetPasswordBloc(),
      child: Scaffold(
        backgroundColor: AppColor.whiteColor,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: IntrinsicHeight(
                    child:
                        BlocListener<ForgetPasswordBloc, ForgetPasswordState>(
                      listener: (context, state) {
                        if (state is Success) {
                          context
                              .goNamed('reset-password-page', queryParameters: {
                            'email': _emailController.text,
                          });
                        }

                        // if (state is Loading) {
                        //   showDialog(
                        //     context: context,
                        //     barrierDismissible: false,
                        //     builder: (context) => WillPopScope(
                        //       onWillPop: () async => false,
                        //       child: const Center(
                        //         child: CircularProgressIndicator(
                        //           color: AppColor.primaryColor,
                        //         ),
                        //       ),
                        //     ),
                        //   );
                        // }

                        if (state is Error) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(state.errorMessage)),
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
                              "Quên mật khẩu".toUpperCase(),
                              style: AppTextStyle.montStyle.copyWith(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppColor.blackColor,
                              ),
                            ),
                            const SizedBox(height: 32.0),
                            BlocBuilder<ForgetPasswordBloc,
                                ForgetPasswordState>(
                              builder: (context, state) {
                                return Column(
                                  children: [
                                    MyTextField(
                                      controller: _emailController,
                                      label: "Email:",
                                      keyBoardType: TextInputType.emailAddress,
                                      errorText: (state is Loaded)
                                          ? state.emailError
                                          : null,
                                    ),
                                    const SizedBox(height: 12.0),
                                    Align(
                                      alignment: Alignment.bottomRight,
                                      child: GestureDetector(
                                        onTap: () {
                                          context
                                              .read<ForgetPasswordBloc>()
                                              .add(
                                                ForgetPasswordEvent.sendOTP(
                                                    _emailController.text),
                                              );
                                        },
                                        child: Text(
                                          "Gửi OTP",
                                          style:
                                              AppTextStyle.montStyle.copyWith(
                                            color: AppColor.primaryColor,
                                            fontWeight: FontWeight.w600,
                                            fontSize: AppValue.smallFontSize,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12.0),
                                    MyTextField(
                                      controller: _otpController,
                                      label: "OTP:",
                                      keyBoardType: TextInputType.number,
                                      errorText: (state is Loaded)
                                          ? state.otpError
                                          : null,
                                    ),
                                    const SizedBox(height: 32.0),
                                    state is Loading
                                        ? const CircularProgressIndicator()
                                        : MyButton(
                                            width: myScreen.width * 0.45,
                                            label: "Tiếp tục",
                                            onTap: () {
                                              context
                                                  .read<ForgetPasswordBloc>()
                                                  .add(
                                                    ForgetPasswordEvent
                                                        .confirmOTP(
                                                      email:
                                                          _emailController.text,
                                                      providedCode:
                                                          _otpController.text,
                                                    ),
                                                  );
                                            },
                                          ),
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: 16.0),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Bạn đã có tài khoản? ",
                                  style: AppTextStyle.montStyle.copyWith(
                                    fontSize: AppValue.smallFontSize,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    context.pushNamed('login-page');
                                  },
                                  child: Text(
                                    "Đăng nhập ngay!",
                                    style: AppTextStyle.montStyle.copyWith(
                                      fontSize: AppValue.smallFontSize,
                                      fontWeight: FontWeight.w600,
                                      color: AppColor.primaryColor,
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
