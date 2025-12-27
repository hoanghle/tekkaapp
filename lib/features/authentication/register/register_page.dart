import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/authentication/register/bloc/register_bloc.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_text_field.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _rePasswordController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final Size myScreen = MediaQuery.of(context).size;
    return BlocProvider(
      create: (context) => RegisterBloc(),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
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
                    child: BlocListener<RegisterBloc, RegisterState>(
                      listener: (context, state) {
                        if (state is Success) {
                          Navigator.pop(context);
                          context.goNamed('register-otp-page',
                              queryParameters: {
                                'email': _emailController.text
                              });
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
                        if (state is RegisterError) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(state.message)),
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
                              "Đăng ký".toUpperCase(),
                              style: AppTextStyle.montStyle.copyWith(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppColor.blackColor,
                              ),
                            ),
                            const SizedBox(height: 32.0),
                            BlocBuilder<RegisterBloc, RegisterState>(
                              builder: (context, state) {
                                return Column(
                                  children: [
                                    MyTextField(
                                      controller: _nameController,
                                      label: "Tên:",
                                      keyBoardType: TextInputType.text,
                                      errorText: (state is Initial)
                                          ? state.nameError
                                          : null,
                                    ),
                                    const SizedBox(height: 24.0),
                                    MyTextField(
                                      controller: _phoneController,
                                      label: "Số điện thoại:",
                                      keyBoardType: TextInputType.phone,
                                      errorText: (state is Initial)
                                          ? state.phoneError
                                          : null,
                                    ),
                                    const SizedBox(height: 24.0),
                                    MyTextField(
                                      controller: _emailController,
                                      label: "Email:",
                                      keyBoardType: TextInputType.emailAddress,
                                      errorText: (state is Initial)
                                          ? state.emailError
                                          : null,
                                    ),
                                    const SizedBox(height: 24.0),
                                    MyTextField(
                                      controller: _passwordController,
                                      label: "Mật khẩu:",
                                      keyBoardType: TextInputType.text,
                                      isPassword: true,
                                      errorText: (state is Initial)
                                          ? state.passwordError
                                          : null,
                                    ),
                                    const SizedBox(height: 24.0),
                                    MyTextField(
                                      controller: _rePasswordController,
                                      label: "Nhập lại mật khẩu:",
                                      keyBoardType: TextInputType.text,
                                      isPassword: true,
                                      errorText: (state is Initial)
                                          ? state.rePasswordError
                                          : null,
                                    ),
                                    const SizedBox(height: 16),
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Checkbox(
                                          activeColor: AppColor.primaryColor,
                                          value: state.isTickedPolicyBox,
                                          onChanged: (value) {
                                            context.read<RegisterBloc>().add(
                                                  RegisterEvent.tickPolicyBox(
                                                      value ?? true),
                                                );
                                          },
                                        ),
                                        Expanded(
                                          child: Wrap(
                                            children: [
                                              const Text(
                                                "Tôi đồng ý với ",
                                                style:
                                                    AppTextStyle.contentStyle,
                                              ),
                                              GestureDetector(
                                                onTap: () {
                                                  context
                                                      .pushNamed('policy-page');
                                                },
                                                child: Text(
                                                  "Chính sách và điều khoản ",
                                                  style: AppTextStyle
                                                      .contentStyle
                                                      .copyWith(
                                                    color:
                                                        AppColor.primaryColor,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                              const Text(
                                                "của ứng dụng",
                                                style:
                                                    AppTextStyle.contentStyle,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 32.0),
                                    MyButton(
                                      width: myScreen.width * 0.45,
                                      label: "Đăng ký",
                                      buttonColor:
                                          state.isTickedPolicyBox == true
                                              ? AppColor.primaryColor
                                              : AppColor.disableColor,
                                      onTap: () {
                                        if (state.isTickedPolicyBox) {
                                          context.read<RegisterBloc>().add(
                                                  RegisterEvent
                                                      .validateRegister(
                                                name: _nameController.text,
                                                phone: _phoneController.text,
                                                email: _emailController.text,
                                                password:
                                                    _passwordController.text,
                                                rePassword:
                                                    _rePasswordController.text,
                                              ));
                                        }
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
                                    "Đăng nhập",
                                    style: AppTextStyle.montStyle.copyWith(
                                      color: AppColor.primaryColor,
                                      fontWeight: FontWeight.w600,
                                      fontSize: AppValue.smallFontSize,
                                    ),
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
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
