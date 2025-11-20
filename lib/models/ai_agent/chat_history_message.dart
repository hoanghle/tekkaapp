import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/models/ai_agent/ai_chat_message.dart';

part 'chat_history_message.freezed.dart';
part 'chat_history_message.g.dart';

@freezed
class ChatHistoryMessage with _$ChatHistoryMessage {
  const factory ChatHistoryMessage({
    @JsonKey(name: 'id') @Default(0) int id,
    @JsonKey(name: 'session_id') @Default("") String sessionId,
    @JsonKey(name: 'message') required AiChatResponse message,
  }) = _ChatHistoryMessage;

  factory ChatHistoryMessage.fromJson(Map<String, dynamic> json) => _$ChatHistoryMessageFromJson(json);
}