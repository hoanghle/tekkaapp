import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/widgets/chat_bubble.dart';
import 'package:tekka_flutter_project/widgets/my_icon_button.dart';

class AIChatBotScreen extends StatefulWidget {
  const AIChatBotScreen({super.key});

  @override
  State<AIChatBotScreen> createState() => _AIChatBotScreenState();
}

class _AIChatBotScreenState extends State<AIChatBotScreen> {
  final TextEditingController _questionController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final Size screen = MediaQuery.of(context).size;
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: _buildChatArea(),
          ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      width: double.infinity,
      height: 60,
      decoration: const BoxDecoration(
        color: AppColor.primaryColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Row(
        children: [
          Image.asset(AppString.mascotFull, width: 65, height: 65),
          const SizedBox(width: 4),
          Text(
            "Trợ lý ảo Tebo",
            style: AppTextStyle.contentStyle.copyWith(
              color: AppColor.whiteColor,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _questionController,
              decoration: InputDecoration(
                hintText: "Nhập tin nhắn...",
                hintStyle: AppTextStyle.contentStyle
                    .copyWith(color: AppColor.greyIconColor),
                enabledBorder: const OutlineInputBorder(
                  borderRadius: AppBoxDecoration.textFieldBorderRadius,
                  borderSide:
                      BorderSide(color: AppColor.lightGreyColor, width: 1.0),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderRadius: AppBoxDecoration.textFieldBorderRadius,
                  borderSide:
                      BorderSide(color: AppColor.lightGreyColor, width: 1.0),
                ),
                fillColor: AppColor.lightGreyColor,
                filled: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(top: 6.0),
            child: MyIconButton(
              iconUrl: AppString.sendIcon,
              size: 24,
              onTap: () {},
            ),
          )
        ],
      ),
    );
  }

  Widget _buildChatArea() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView(
        shrinkWrap: true,
        physics: const BouncingScrollPhysics(),
        children: [
          const SizedBox(height: 16),
          ChatBubble(),
          const SizedBox(height: 16),
          ChatBubble(isMe: true),
          const SizedBox(height: 16),
          ChatBubble(),
          const SizedBox(height: 16),
          ChatBubble(isMe: true),
          const SizedBox(height: 16),
          ChatBubble(),
          const SizedBox(height: 16),
          ChatBubble(isMe: true),
          const SizedBox(height: 16),
          ChatBubble(),
          const SizedBox(height: 16),
          ChatBubble(isMe: true),
          const SizedBox(height: 16),
          ChatBubble(),
          const SizedBox(height: 16),
          ChatBubble(isMe: true),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
