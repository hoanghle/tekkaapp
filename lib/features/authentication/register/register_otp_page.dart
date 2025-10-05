import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/authentication/register/bloc/register_bloc.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_text_field.dart';

class RegisterOTPPage extends StatefulWidget {
  const RegisterOTPPage({super.key, required this.email});

  final String email;

  @override
  State<RegisterOTPPage> createState() => _RegisterOTPPageState();
}

class _RegisterOTPPageState extends State<RegisterOTPPage> {
  final TextEditingController _OTPController = TextEditingController();

  Timer? _timer;
  int _countdown = 0;
  bool get _canResend => _countdown == 0;

  @override
  void dispose() {
    _timer?.cancel();
    _OTPController.dispose();
    super.dispose();
  }

  void _startCountdown() {
    setState(() {
      _countdown = 30;
    });

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_countdown > 0) {
          _countdown--;
        } else {
          timer.cancel();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final Size myScreen = MediaQuery.of(context).size;
    return BlocProvider(
        create: (context) => RegisterBloc(),
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          backgroundColor: AppColor.whiteColor,
          body: BlocListener<RegisterBloc, RegisterState>(
            listener: (context, state) {
              if (state is Success) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text("Đăng ký thành công!"),
                ));
                context.goNamed('login-page');
              }

              if (state is ResendOTPSuccess) {
                _startCountdown();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text("Gửi lại thành công! Vui lòng kiểm tra email"),
                ));
              }
              if (state is RegisterError) {
                //Navigator.pop(context);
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
                  const SizedBox(height: 12.0),
                  Text(
                    "Mã OTP đã được gửi qua email:\n${widget.email}\nVui lòng không được gửi mã cho bất kỳ ai.", //${widget.email}
                    style: AppTextStyle.montStyle.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColor.blackColor,
                    ),
                  ),
                  const SizedBox(height: 32.0),
                  BlocBuilder<RegisterBloc, RegisterState>(
                    builder: (context, state) {
                      return Column(
                        children: [
                          MyTextField(
                            controller: _OTPController,
                            label: "OTP:",
                            keyBoardType: TextInputType.text,
                            errorText:
                                (state is Initial) ? state.otpError : null,
                          ),
                          const SizedBox(height: 12.0),
                          Align(
                            alignment: Alignment.bottomRight,
                            child: GestureDetector(
                              onTap: () {
                                if (!_canResend) {
                                  return;
                                }
                                context.read<RegisterBloc>().add(
                                    RegisterEvent.resendOTP(
                                        email: widget.email));
                              },
                              child: Text(
                                _canResend ? "Gửi lại OTP" : "$_countdown giây",
                                style: AppTextStyle.montStyle.copyWith(
                                  color: AppColor.primaryColor,
                                  fontWeight: FontWeight.w600,
                                  fontSize: AppValue.smallFontSize,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 32.0),
                          if (state is Loading)
                            const Center(child: CircularProgressIndicator())
                          else
                            MyButton(
                              width: myScreen.width * 0.45,
                              label: "Đăng ký",
                              onTap: () {
                                context.read<RegisterBloc>().add(
                                    RegisterEvent.verifyAccount(
                                        email: widget.email,
                                        otp: _OTPController.text));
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
        ));
  }
}
