import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';

class DetailedVoucherPage extends StatelessWidget {
  const DetailedVoucherPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: MyAppBar(),
      body: Padding(
        padding: AppPadding.pageHorizontalPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Chi tiết voucher".toUpperCase(),
                style: AppTextStyle.headerStyle),
            const SizedBox(height: 24),
            _buildContent(
              title: "Mã voucher",
              content: "DISCOUNT100K",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent({
    required String title,
    required String content,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyle.subTitleStyle,
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: AppTextStyle.contentStyle.copyWith(
            fontWeight: FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
