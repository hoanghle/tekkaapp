import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

class MyDropdownButton<T> extends StatefulWidget {
  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final String? errorText;
  final bool isReadOnly;
  final String? prefixIcon;

  const MyDropdownButton({
    super.key,
    required this.label,
    required this.items,
    required this.onChanged,
    this.value,
    this.errorText,
    this.isReadOnly = false,
    this.prefixIcon,
  });

  @override
  State<MyDropdownButton<T>> createState() => _MyDropdownButtonState<T>();
}

class _MyDropdownButtonState<T> extends State<MyDropdownButton<T>> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 12.0),
          child: Text(
            widget.label,
            style: AppTextStyle.lableStyle.copyWith(fontWeight: FontWeight.w500),
          ),
        ),
        const SizedBox(height: 8.0),
        InputDecorator(
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
            enabledBorder: const OutlineInputBorder(
              borderRadius: AppBoxDecoration.textFieldBorderRadius,
              borderSide: BorderSide(color: AppColor.greyBorderColor, width: 1.0),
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
                ? Padding(
              padding: const EdgeInsets.only(left: 12.0, right: 8.0),
              child: Image.asset(widget.prefixIcon!, width: 20, height: 20),
            )
                : null,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: widget.value,
              isExpanded: true,
              hint: Text(widget.label, style: AppTextStyle.montStyle),
              items: widget.items,
              onChanged: widget.isReadOnly ? null : widget.onChanged,
              icon: const Icon(Icons.arrow_drop_down, color: AppColor.primaryColor),
              borderRadius: BorderRadius.circular(12),
              dropdownColor: AppColor.whiteColor,
            ),
          ),
        ),
      ],
    );
  }
}
