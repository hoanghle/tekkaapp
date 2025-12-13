import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

class MyAppBar extends StatelessWidget implements PreferredSize {
  final String? title;
  final List<Widget>? actions;
  final bool isCenter;
  final bool isLeadingImplied;
  final Widget? customLeading;
  final Widget? customTitle;

  const MyAppBar({
    super.key,
    this.title,
    this.actions,
    this.isCenter = true,
    this.isLeadingImplied = true,
    this.customLeading,
    this.customTitle,
  }) : preferredSize = const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      title: customTitle ??
          Text(
            title ?? "",
            style: AppTextStyle.headerStyle,
          ),
      centerTitle: isCenter,
      elevation: 0,
      backgroundColor: Colors.white,
      actions: actions,
      leading: customLeading ??
          (isLeadingImplied
              ? GestureDetector(
                  onTap: () => context.pop(true),
                  child: Image.asset(AppString.arrowLeft),
                )
              : null),
    );
  }

  @override
  Widget get child => throw UnimplementedError();

  @override
  final Size preferredSize;
}
