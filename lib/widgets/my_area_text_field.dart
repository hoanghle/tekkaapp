import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

class MyAreaTextField extends StatefulWidget {
  final TextEditingController? controller;
  final int? maxLines;
  final int? maxLength;
  final String? errorText;
  final String label;
  final String? hint;
  const MyAreaTextField({
    super.key,
    this.controller,
    this.maxLines,
    this.maxLength,
    this.errorText,
    this.label = "",
    this.hint,
  });

  @override
  State<MyAreaTextField> createState() => _MyAreaTextFieldState();
}

class _MyAreaTextFieldState extends State<MyAreaTextField> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 12.0, bottom: 8.0),
            child: Text(
              widget.label,
              style:
                  AppTextStyle.lableStyle.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
        TextField(
          controller: widget.controller,
          maxLines: widget.maxLines,
          maxLength: widget.maxLength,
          decoration: InputDecoration(
            errorText: widget.errorText,
            hintText: widget.hint,
            hintStyle: AppTextStyle.contentStyle
                .copyWith(color: AppColor.greyContentColor),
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
        ),
      ],
    );
  }
}
