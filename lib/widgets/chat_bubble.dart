import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:markdown_widget/markdown_widget.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/widgets/my_icon_button.dart';

class ChatBubble extends StatefulWidget {
  final bool isMe;
  final String message;

  const ChatBubble({
    super.key,
    this.isMe = false,
    required this.message,
  });

  @override
  State<ChatBubble> createState() => _ChatBubbleState();
}

class _ChatBubbleState extends State<ChatBubble> {
  bool isCopiedSuccess = false;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: widget.isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            decoration: BoxDecoration(
              color:
                  widget.isMe ? AppColor.primaryColor : AppColor.lightGreyColor,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(widget.isMe ? 16 : 3),
                bottomRight: Radius.circular(widget.isMe ? 3 : 16),
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
              ),
            ),
            child: !widget.isMe
                ? _buildMarkdown(widget.message)
                : Text(
                    widget.message,
                    style: AppTextStyle.contentStyle.copyWith(
                      fontSize: 13,
                      color: AppColor.whiteColor,
                    ),
                  ),
          ),
          if (!widget.isMe) ...[
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 16.0),
              child: MyIconButton(
                iconUrl: isCopiedSuccess
                    ? AppString.checkSuccessIcon
                    : AppString.copyIcon,
                size: 18,
                onTap: () async {
                  await Clipboard.setData(ClipboardData(text: widget.message));
                  setState(() {
                    isCopiedSuccess = true;
                    Future.delayed(const Duration(seconds: 1), () {
                      if (mounted) {
                        setState(() {
                          isCopiedSuccess = false;
                        });
                      }
                    });
                  });
                },
              ),
            ),
            const SizedBox(height: 12),
          ]
        ],
      ),
    );
  }

  Widget _buildMarkdown(String markdown) {
    final cleanedMarkdown = _removeCodeBlocks(markdown);
    return MarkdownBlock(
      data: cleanedMarkdown,
      config: MarkdownConfig(
        configs: const [
          PConfig(
            textStyle: TextStyle(
              fontSize: 14,
              fontFamily: AppTextStyle.montFont,
              color: Colors.black,
            ),
          ),
          H1Config(
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              fontFamily: AppTextStyle.montFont,
              color: Colors.black,
            ),
          ),
          H2Config(
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              fontFamily: AppTextStyle.montFont,
              color: Colors.black,
            ),
          ),
          H3Config(
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              fontFamily: AppTextStyle.montFont,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  String _removeCodeBlocks(String markdown) {
    final codeBlockPattern =
        RegExp(r'```[a-z]*\n?([\s\S]*?)```', multiLine: true);
    return markdown.replaceAllMapped(codeBlockPattern, (match) {
      final content = match.group(1) ?? '';
      return content.trim();
    });
  }
}
