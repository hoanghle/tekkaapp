import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/constants/ui_values.dart';

// my_back_header.dart
class MyBackHeader extends StatelessWidget {
  final String? backToRoute;
  final Map<String, String>? pathParameters;

  const MyBackHeader({
    super.key,
    this.backToRoute,
    this.pathParameters,
  });

  @override
  Widget build(BuildContext context) {
    final double topPadding = MediaQuery.of(context).padding.top;

    return Padding(
      padding: EdgeInsets.only(left: 16.0, top: topPadding),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (backToRoute != null) {
            context.goNamed(backToRoute!, pathParameters: pathParameters ?? {});
          } else if (context.canPop()) {
            context.pop();
          } else {
            context.go('/');
          }
        },
        child: const Icon(
          Icons.chevron_left,
          color: AppColor.primaryColor,
          size: 34,
        ),
      ),
    );
  }
}
