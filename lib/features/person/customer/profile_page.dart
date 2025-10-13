import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/core/services/session_data.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_text_field.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final TextEditingController _nameController = TextEditingController();
  int genderPick = 1;
  @override
  Widget build(BuildContext context) {
    final Size myScreen = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: const MyAppBar(),
      body: Padding(
        padding: AppPadding.pageHorizontalPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Hồ sơ người dùng".toUpperCase(),
              style: AppTextStyle.headerStyle,
            ),
            const SizedBox(height: 8.0),
            Center(
              child: Image.asset(
                AppString.userDefaultAvatar,
                width: 100,
                height: 100,
              ),
            ),
            const SizedBox(height: 16.0),
            MyTextField(
              controller: _nameController,
              label: "Họ và tên",
              hintText: SessionData.mine?.username ?? "",
            ),
            const SizedBox(height: 24.0),
            MyTextField(
              label: "Email",
              hintText: SessionData.mine?.email ?? "",
            ),
            const SizedBox(height: 24.0),
            MyTextField(
              label: "Số điện thoại",
              hintText: SessionData.mine?.phoneNumber ?? "",
            ),
            const SizedBox(height: 16.0),
            RadioTheme(
              data: RadioThemeData(
                fillColor: WidgetStateProperty.resolveWith<Color>(
                  (states) {
                    if (states.contains(WidgetState.selected)) {
                      return AppColor.primaryColor;
                    }
                    return Colors.grey;
                  },
                ),
              ),
              child: Row(
                children: [
                  Radio<int>(
                    value: 1,
                    groupValue: genderPick,
                    onChanged: (value) {},
                  ),
                  const Text('Nam'),
                  const SizedBox(width: 16),
                  Radio<int>(
                    value: 0,
                    groupValue: genderPick,
                    onChanged: (value) {},
                  ),
                  const Text('Nữ'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: MyButton(
                width: myScreen.width * 0.5,
                label: "Lưu",
                onTap: () {},
              ),
            ),
          ],
        ),
      ),
    );
  }
}
