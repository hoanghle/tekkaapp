import 'dart:convert';

import 'package:http/http.dart';
import 'package:tekka_flutter_project/core/configs/api/api_urls.dart';
import 'package:tekka_flutter_project/core/constants/numbers.dart';
import 'package:tekka_flutter_project/core/services/api_service.dart';
import 'package:tekka_flutter_project/core/services/session_data.dart';
import 'package:tekka_flutter_project/models/ai_agent/ai_chat_message.dart';
import 'package:tekka_flutter_project/models/ai_agent/chat_history_message.dart';

class AIAgentUsecase {
  static final AIAgentUsecase _singleton = AIAgentUsecase._internal();
  factory AIAgentUsecase() => _singleton;
  AIAgentUsecase._internal();

  Future<List<ChatHistoryMessage>> getChatHistory({
    required String sessionId,
    int page = 1,
    int limit = AppNumber.limitLoad,
  }) async {
    try {
      final Response response = await ApiService().post(
          ApiUrls().apiGetChatBotHistory(
            sessionId: int.parse(sessionId),
            page: page,
            limit: limit,
          ),
          {});
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> list = data["data"];
      return list.map((e) => ChatHistoryMessage.fromJson(e)).toList();
    } catch (e) {
      print("Error at getChatHistory usecase: $e");
      rethrow;
    }
  }

  Future<AiChatResponse?> sendChatBotMessage(String message) async {
    try {
      final Map<String, dynamic> bodyRequest = {
        "sessionId": SessionData.mine?.id ?? 0,
        "action": "sendMessage",
        "chatInput": message,
      };
      final Response response =
          await ApiService().post(ApiUrls().apiAIChat(), bodyRequest);
      final Map<String, dynamic> data = json.decode(response.body);
      if (response.statusCode != 200) {
        return null;
      } else {
        return AiChatResponse.fromJson(data);
      }
    } catch (e) {
      print("Error at sendChatBotMessage usecase: $e");
      rethrow;
    }
  }

  Future<String> compareProducts(
    List<String> productNames,
    String? aiInstruction,
  ) async {
    try {
      final Map<String, dynamic> bodyRequest = {
        "products": productNames,
        "ai_instruction": aiInstruction ?? ""
      };
      print("bodyRequest compareProducts: $bodyRequest");
      print("ApiUrls().apiAICompare(): ${ApiUrls().apiAICompare()}");
      final Response response =
          await ApiService().post(ApiUrls().apiAICompare(), bodyRequest);
      final Map<String, dynamic> data = json.decode(response.body);
      if (response.statusCode == 200) {
        return data["content"];
      } else {
        return "";
      }
    } catch (e) {
      print("Error at compareProducts usecase: $e");
      rethrow;
    }
  }
}
