import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/widgets/login_required_popup.dart';

Future<void> showLoginRequiredDialog(
  BuildContext context, {
  required VoidCallback onLogin,
}) {
  return showDialog(
    context: context,
    builder: (_) => LoginRequiredDialog(
      onConfirm: onLogin,
    ),
  );
}
