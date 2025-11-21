part of 'ai_agent_bloc.dart';

@freezed
class AiAgentState with _$AiAgentState {
  const factory AiAgentState.initial() = Initial;
  const factory AiAgentState.loading() = Loading;
  const factory AiAgentState.loaded({
    @Default([]) List<AiChatResponse> historyMessages,
    @Default("") String reply,
    @Default(false) bool isReceivingMessage,
    @Default(false) bool isLoadingMore,
    @Default(false) bool hasReachedEnd,
    String? message,
  }) = Loaded;
  const factory AiAgentState.error(String errorMessage) = Error;

  const AiAgentState._();

  String get reply => mapOrNull(loaded: (state) => state.reply) ?? "";
  List<AiChatResponse> get historyMessages => mapOrNull(loaded: (state) => state.historyMessages) ?? [];
  bool get isReceivingMessage => mapOrNull(loaded: (state) => state.isReceivingMessage) ?? false;
  bool get isLoadingMore => mapOrNull(loaded: (state) => state.isLoadingMore) ?? false;
  bool get hasReachedEnd => mapOrNull(loaded: (state) => state.hasReachedEnd) ?? false;
  String? get message => mapOrNull(loaded: (state) => state.message);
}
