import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

class ChatBubble extends StatelessWidget {
  final bool isMe;
  const ChatBubble({
    super.key,
    this.isMe = false,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        decoration: BoxDecoration(
            color: isMe ? AppColor.primaryColor : AppColor.lightGreyColor,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(isMe ? 16 : 3),
              bottomRight: Radius.circular(isMe ? 3 : 16),
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
            )),
        child: Text(
          "Test",
          style: TextStyle(
            color: isMe ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }
}