part of 'ai_agent_bloc.dart';

@freezed
class AiAgentEvent with _$AiAgentEvent {
  const factory AiAgentEvent.started() = _Started;
  const factory AiAgentEvent.getChatHistory(int sessionId) = _GetChatHistory;
  const factory AiAgentEvent.sendMessage(String message) = _SendMessage;
  const factory AiAgentEvent.loadMoreHistoryChat() = _LoadMoreHistoryChat;
}