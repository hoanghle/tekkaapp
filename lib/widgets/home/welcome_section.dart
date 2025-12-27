import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/core/services/session_data.dart';

class WelcomeSection extends StatelessWidget {
  const WelcomeSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppPadding.pageHorizontalPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "WELCOME",
            style: AppTextStyle.montStyle.copyWith(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              foreground: Paint()
                ..shader = const LinearGradient(
                  colors: <Color>[
                    Color(0xFF11E0B2),
                    Color(0xFF0CD6FD),
                    Color(0xFF025BFD),
                  ],
                ).createShader(const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0)),
            ),
          ),
          const SizedBox(height: 10),
          SessionData.mine == null
              ? const Text(
                  "Let's explore the technology!",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: AppTextStyle.montFont,
                  ),
                )
              : Text(
                  SessionData.mine!.username,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
