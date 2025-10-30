import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

class MyTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String label;
  final bool isPassword;
  final String? errorText;
  final int? maxLines;
  final int? maxLength;
  final String? hintText;
  final bool isReadOnly;
  final TextInputType? keyBoardType;
  final String? prefixIcon;
  final String? suffixIcon;
  final VoidCallback? onTap;
  final Function(String)? onSubmit;

  const MyTextField({
    super.key,
    this.label = "",
    this.isPassword = false,
    this.controller,
    this.errorText,
    this.maxLines,
    this.maxLength,
    this.hintText,
    this.isReadOnly = false,
    this.keyBoardType,
    this.prefixIcon,
    this.suffixIcon,
    this.onTap,
    this.onSubmit,
  });

  @override
  State<MyTextField> createState() => _MyTextFieldState();
}

class _MyTextFieldState extends State<MyTextField> {
  bool isHiddenPassword = true;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 12.0),
            child: Text(
              widget.label,
              style:
                  AppTextStyle.lableStyle.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
        const SizedBox(height: 8.0),
        TextField(
          readOnly: widget.isReadOnly,
          controller: widget.controller,
          keyboardType: widget.keyBoardType ?? TextInputType.text,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.only(left: 16.0),
            hintText: widget.hintText,
            enabledBorder: const OutlineInputBorder(
              borderRadius: AppBoxDecoration.textFieldBorderRadius,
              borderSide:
                  BorderSide(color: AppColor.greyBorderColor, width: 1.0),
            ),
            focusedBorder: const OutlineInputBorder(
              borderRadius: AppBoxDecoration.textFieldBorderRadius,
              borderSide: BorderSide(color: AppColor.primaryColor, width: 1.0),
            ),
            errorBorder: const OutlineInputBorder(
              borderRadius: AppBoxDecoration.textFieldBorderRadius,
              borderSide: BorderSide(color: AppColor.alertColor, width: 1.0),
            ),
            focusedErrorBorder: const OutlineInputBorder(
              borderRadius: AppBoxDecoration.textFieldBorderRadius,
              borderSide: BorderSide(color: AppColor.alertColor, width: 1.0),
            ),
            errorText: widget.errorText,
            prefixIcon: widget.prefixIcon != null
                ? Image.asset(widget.prefixIcon!)
                : null,
            suffixIcon: widget.suffixIcon != null
                ? Image.asset(widget.suffixIcon!)
                : widget.isPassword
                    ? IconButton(
                        icon: Icon(
                          isHiddenPassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: AppColor.primaryColor,
                        ),
                        onPressed: () {
                          setState(() {
                            isHiddenPassword = !isHiddenPassword;
                          });
                        },
                      )
                    : null,
          ),
          obscureText: widget.isPassword ? isHiddenPassword : false,
          maxLength: widget.maxLength,
          maxLines: widget.maxLines ?? 1,
          onTap: widget.onTap,
          onSubmitted: (value) {
            if (widget.onSubmit != null) {
              widget.onSubmit!(value);
            }
          },
        ),
      ],
    );
  }
}
