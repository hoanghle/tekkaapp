import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/core/constants/numbers.dart';
import 'package:tekka_flutter_project/core/services/session_data.dart';
import 'package:tekka_flutter_project/models/ai_agent/ai_chat_message.dart';
import 'package:tekka_flutter_project/models/ai_agent/chat_history_message.dart';
import 'package:tekka_flutter_project/usecases/ai_agent_usecase.dart';

part 'ai_agent_event.dart';
part 'ai_agent_state.dart';
part 'ai_agent_bloc.freezed.dart';

class AiAgentBloc extends Bloc<AiAgentEvent, AiAgentState> {
  final AIAgentUsecase _aiAgentUsecase = AIAgentUsecase();
  List<AiChatResponse> _historyMessages = [];
  int currentPage = 1;

  AiAgentBloc() : super(const AiAgentState.initial()) {
    on<_GetChatHistory>(_handleGetChatHistory);
    on<_SendMessage>(_handleSendMessage);
    on<_LoadMoreHistoryChat>(_handleLoadMoreHistoryChat);
  }

  FutureOr<void> _handleGetChatHistory(
    _GetChatHistory event,
    Emitter<AiAgentState> emit,
  ) async {
    try {
      final List<ChatHistoryMessage> messages = await _aiAgentUsecase
          .getChatHistory(sessionId: SessionData.mine!.id.toString());
      _historyMessages = messages.map((e) => e.message).toList();
      emit(AiAgentState.loaded(historyMessages: _historyMessages));
    } catch (e) {
      print("Error at get chat history: $e");
      emit(const AiAgentState.error("Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleSendMessage(
    _SendMessage event,
    Emitter<AiAgentState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        final AiChatResponse newMessage = AiChatResponse(
          content: event.message,
          type: "human",
        );
        _historyMessages = [newMessage, ..._historyMessages];
        emit(loadedState.copyWith(
          historyMessages: _historyMessages,
          isReceivingMessage: true,
        ));
        final AiChatResponse? response =
            await _aiAgentUsecase.sendChatBotMessage(event.message);
        if (response != null) {
          _historyMessages = [response, ..._historyMessages];

          emit(loadedState.copyWith(
            historyMessages: _historyMessages,
            isReceivingMessage: false,
          ));
        }
      } else {
        emit(const AiAgentState.error("Đã có lỗi xảy ra, vui lòng thử lại!"));
      }
    } catch (e) {
      print("Error at send message chat bot: $e");
      emit(const AiAgentState.error("Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleLoadMoreHistoryChat(
    _LoadMoreHistoryChat event,
    Emitter<AiAgentState> emit,
  ) async {
    if (state is Loaded) {
      final loadedState = state as Loaded;
      if (loadedState.isLoadingMore || loadedState.hasReachedEnd) return;
      emit(loadedState.copyWith(isLoadingMore: true));
      try {
        final List<ChatHistoryMessage> messages = await _aiAgentUsecase
            .getChatHistory(sessionId: SessionData.mine!.id.toString(), page: currentPage + 1);
        final bool hasReachedEnd = messages.length < AppNumber.limitLoad;
        _historyMessages = [..._historyMessages, ...messages.map((e) => e.message)];
        currentPage += 1;
        emit(loadedState.copyWith(
          historyMessages: _historyMessages,
          isLoadingMore: false,
          hasReachedEnd: hasReachedEnd,
        ));
      } catch (e) {
        print("Error at load more history chat: $e");
        emit(loadedState.copyWith(isLoadingMore: false, message: "Đã có lỗi xảy ra, vui lòng thử lại!"));
      }
    }
  }
}
