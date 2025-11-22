import 'package:freezed_annotation/freezed_annotation.dart';

part 'ai_chat_message.freezed.dart';
part 'ai_chat_message.g.dart';

@freezed 
class AiChatResponse with _$AiChatResponse {
  const factory AiChatResponse({
    @JsonKey(name: "type") @Default("human") String type,
    @JsonKey(name: "content") @Default("") String content,
 }) = _AiChatResponse;

  factory AiChatResponse.fromJson(Map<String, dynamic> json) => _$AiChatResponseFromJson(json);
}