import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

class MyAreaTextField extends StatefulWidget {
  final TextEditingController? controller;
  final int? maxLines;
  final int? maxLength;
  final String? errorText;
  const MyAreaTextField({
    super.key,
    this.controller,
    this.maxLines,
    this.maxLength,
    this.errorText,
  });

  @override
  State<MyAreaTextField> createState() => _MyAreaTextFieldState();
}

class _MyAreaTextFieldState extends State<MyAreaTextField> {
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      maxLines: widget.maxLines,
      maxLength: widget.maxLength,
      decoration: InputDecoration(
        errorText: widget.errorText,
        enabledBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(8.0)),
          borderSide: BorderSide(
            color: AppColor.greyBorderColor,
            width: 1.0,
          ),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(8.0)),
          borderSide: BorderSide(
            color: AppColor.primaryColor,
            width: 1.0,
          ),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(8.0)),
          borderSide: BorderSide(
            color: AppColor.alertColor,
            width: 1.0,
          ),
        ),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 10.0,
          horizontal: 8.0,
        ),
      ),
    );
  }
}
