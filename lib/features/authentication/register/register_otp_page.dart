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

  @override
  void dispose() {
    _OTPController.dispose();
    super.dispose();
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
                context
                    .read<RegisterBloc>()
                    .add(const RegisterEvent.startCountdown());
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content:
                      Text("Gửi lại OTP thành công! Vui lòng kiểm tra email"),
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
                  const SizedBox(height: 12.0),
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: "Mã OTP đã được gửi qua email ",
                          style: AppTextStyle.contentStyle.copyWith(fontSize: AppValue.defaultFontSize),
                        ),
                        TextSpan(
                          text: widget.email,
                          style: AppTextStyle.contentStyle.copyWith(
                            color: AppColor.primaryColor,
                            fontWeight: FontWeight.w600,
                            fontSize: AppValue.defaultFontSize,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    "Vui lòng không gửi mã cho bất kỳ ai!",
                    style: AppTextStyle.contentStyle.copyWith(fontSize: AppValue.defaultFontSize),
                  ),
                  const SizedBox(height: 32.0),
                  BlocBuilder<RegisterBloc, RegisterState>(
                    builder: (context, state) {
                      final countdown = state is Initial ? state.countdown : 0;
                      final canResend = countdown == 0;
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
                                if (!canResend) {
                                  return;
                                }
                                context.read<RegisterBloc>().add(
                                    RegisterEvent.resendOTP(
                                        email: widget.email));
                              },
                              child: Text(
                                canResend ? "Gửi lại OTP" : "$countdown giây",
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
                            const Center(child: CircularProgressIndicator(
                              color: AppColor.primaryColor,
                            ))
                          else
                            MyButton(
                              width: myScreen.width * 0.45,
                              label: "Xác thực",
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
