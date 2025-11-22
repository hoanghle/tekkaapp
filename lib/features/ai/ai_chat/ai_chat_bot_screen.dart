import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/ai/ai_chat/bloc/ai_agent_bloc.dart';
import 'package:tekka_flutter_project/widgets/chat_bubble.dart';
import 'package:tekka_flutter_project/widgets/my_icon_button.dart';

class AIChatBotScreen extends StatefulWidget {
  const AIChatBotScreen({super.key});

  @override
  State<AIChatBotScreen> createState() => _AIChatBotScreenState();
}

class _AIChatBotScreenState extends State<AIChatBotScreen> {
  final TextEditingController _questionController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  @override
  void initState() {
    super.initState();
    _checkScroll();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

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
      child: BlocBuilder<AiAgentBloc, AiAgentState>(
        builder: (context, state) {
          return Column(
            children: [
              _buildHeader(),
              Expanded(
                child: state is Loaded
                    ? _buildChatArea(context)
                    : const Center(
                        child: CircularProgressIndicator(
                            color: AppColor.primaryColor),
                      ),
              ),
              _buildInputArea(context),
            ],
          );
        },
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

  Widget _buildChatArea(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: BlocBuilder<AiAgentBloc, AiAgentState>(
        builder: (context, state) {
          final showBotLoading = state.isReceivingMessage;
          final showLoadMore = state.isLoadingMore;
          final messageCount = state.historyMessages.length;

          // Tổng item:
          // - 1 bubble bot typing (nếu có)
          // - messages
          // - 1 loading-more (nếu có)
          final totalCount =
              messageCount + (showBotLoading ? 1 : 0) + (showLoadMore ? 1 : 0);

          return ListView.separated(
            controller: _scrollController,
            reverse: true,
            physics: const BouncingScrollPhysics(),
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemCount: totalCount,
            itemBuilder: (context, index) {
              int offset = 0;
              if (showBotLoading && index == 0) {
                return Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    decoration: const BoxDecoration(
                      color: AppColor.lightGreyColor,
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(3),
                        bottomRight: Radius.circular(16),
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                      ),
                    ),
                    child: Image.asset(
                      AppString.loadingGif,
                      height: 35,
                      width: 50,
                    ),
                  ),
                );
              }
              if (showBotLoading) offset++;
              
              if (showLoadMore && index == totalCount - 1) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: CircularProgressIndicator(
                      color: AppColor.primaryColor,
                    ),
                  ),
                );
              }

              // 3) Normal message
              final realIndex = index - offset;
              final item = state.historyMessages[realIndex];
              return ChatBubble(
                message: item.content,
                isMe: item.type == "human",
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildInputArea(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: BlocBuilder<AiAgentBloc, AiAgentState>(
        builder: (context, state) {
          return Row(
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
                      borderSide: BorderSide(
                          color: AppColor.lightGreyColor, width: 1.0),
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderRadius: AppBoxDecoration.textFieldBorderRadius,
                      borderSide: BorderSide(
                          color: AppColor.lightGreyColor, width: 1.0),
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
                  onTap: () {
                    if (_questionController.text != "") {
                      context.read<AiAgentBloc>().add(
                          AiAgentEvent.sendMessage(_questionController.text));
                      _questionController.clear();
                    }
                  },
                ),
              )
            ],
          );
        },
      ),
    );
  }

  void _checkScroll() {
    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        context
            .read<AiAgentBloc>()
            .add(const AiAgentEvent.loadMoreHistoryChat());
      }
    });
  }
}
