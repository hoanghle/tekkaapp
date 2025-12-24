import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

import '../core/constants/ui_values.dart';

class MySearchField extends StatefulWidget {
  final String hintText;
  final ValueChanged<String> onChanged;
  final Function(String)? onSubmit;
  final TextEditingController? controller;
  final EdgeInsetsGeometry? margin;

  const MySearchField({
    Key? key,
    required this.hintText,
    required this.onChanged,
    this.controller,
    this.margin,
    this.onSubmit,
  }) : super(key: key);

  @override
  State<MySearchField> createState() => _MySearchFieldState();
}

class _MySearchFieldState extends State<MySearchField> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _controller.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: widget.margin ?? const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: _controller,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmit,
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: AppTextStyle.montStyle.copyWith(
            color: AppColor.greyBorderColor,
            fontSize: 14,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          prefixIcon: const Icon(
            Icons.search,
            color: AppColor.primaryColor,
            size: 22,
          ),
          suffixIcon: _controller.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(
                    Icons.clear,
                    color: AppColor.primaryColor,
                    size: 20,
                  ),
                  onPressed: () {
                    _controller.clear();
                    widget.onChanged('');
                  },
                )
              : null,
          enabledBorder: const OutlineInputBorder(
            borderRadius: AppBoxDecoration.textFieldBorderRadius,
            borderSide: BorderSide(
              color: AppColor.greyBorderColor,
              width: 1.0,
            ),
          ),
          focusedBorder: const OutlineInputBorder(
            borderRadius: AppBoxDecoration.textFieldBorderRadius,
            borderSide: BorderSide(
              color: AppColor.primaryColor,
              width: 1.5,
            ),
          ),
          filled: true,
          fillColor: AppColor.whiteColor,
        ),
      ),
    );
  }
}