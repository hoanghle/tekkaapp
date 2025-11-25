class UnreadNotiResponse {
  final int orderUnreadCount;
  final int systemUnreadCount;
  final int totalUnreadCount;

  UnreadNotiResponse({
    required this.orderUnreadCount,
    required this.systemUnreadCount,
    required this.totalUnreadCount,
  });

  factory UnreadNotiResponse.fromJson(Map<String, dynamic> json) => UnreadNotiResponse(
    orderUnreadCount: json["personal_unread"],
    systemUnreadCount: json["global_unread"],
    totalUnreadCount: json["total_unread"],
  );
}