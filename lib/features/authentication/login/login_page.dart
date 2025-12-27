import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/core/services/session_data.dart';
import 'package:tekka_flutter_project/features/authentication/login/bloc/login_bloc.dart';
import 'package:tekka_flutter_project/models/role/user_role.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_text_field.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final Size myScreen = MediaQuery.of(context).size;
    return BlocProvider(
      create: (context) => LoginBloc(),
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
                    child: BlocListener<LoginBloc, LoginState>(
                      listener: (context, state) {
                        if (state is Success) {
                          if (SessionData.mine!.role == UserRole.admin) {
                            context.goNamed('statistics-page');
                          } else {
                            context.goNamed('home-page');
                          }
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
                            SnackBar(content: Text(state.message)),
                          );
                        }
                    
                        if (state is NotVerified) {
                          context.goNamed('register-otp-page', queryParameters: {
                            'email': _emailController.text,
                          });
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
                              "Đăng nhập".toUpperCase(),
                              style: AppTextStyle.montStyle.copyWith(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppColor.blackColor,
                              ),
                            ),
                            const SizedBox(height: 32.0),
                            BlocBuilder<LoginBloc, LoginState>(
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
                                    const SizedBox(height: 24.0),
                                    MyTextField(
                                      controller: _passwordController,
                                      label: "Mật khẩu:",
                                      isPassword: true,
                                      keyBoardType: TextInputType.text,
                                      errorText: (state is Loaded)
                                          ? state.passwordError
                                          : null,
                                    ),
                                    const SizedBox(height: 12.0),
                                    Align(
                                      alignment: Alignment.bottomRight,
                                      child: GestureDetector(
                                        onTap: () {
                                          context
                                              .pushNamed('forget-password-page');
                                        },
                                        child: Text(
                                          "Quên mật khẩu?",
                                          style: AppTextStyle.montStyle.copyWith(
                                            color: AppColor.primaryColor,
                                            fontWeight: FontWeight.w600,
                                            fontSize: AppValue.smallFontSize,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 32.0),
                                    state is Loading
                                        ? const CircularProgressIndicator(
                                            color: AppColor.primaryColor)
                                        : MyButton(
                                            width: myScreen.width * 0.45,
                                            label: "Đăng nhập",
                                            onTap: () {
                                              context.read<LoginBloc>().add(
                                                    LoginEvent.login(
                                                      email:
                                                          _emailController.text,
                                                      password:
                                                          _passwordController
                                                              .text,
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
                                  "Bạn chưa có tài khoản? ",
                                  style: AppTextStyle.montStyle.copyWith(
                                    fontSize: AppValue.smallFontSize,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    context.pushNamed('register-page');
                                  },
                                  child: Text(
                                    "Đăng ký ngay",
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
