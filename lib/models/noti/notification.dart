import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification.freezed.dart';
part 'notification.g.dart';

@freezed
class Notification with _$Notification {
  const factory Notification({
    @JsonKey(name: 'id') required int id,
    @JsonKey(name: 'title') @Default('') String title,
    @JsonKey(name: 'body') @Default('') String body,
    @JsonKey(name: 'data') NotificationData? notiData,
    @JsonKey(name: 'is_global') @Default(false) bool isGlobal,
    @JsonKey(name: 'is_read') @Default(false) bool isRead,
    @JsonKey(name: 'is_system') @Default(false) bool isSystem,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
    @JsonKey(name: 'read_at') String? readAt,
    @JsonKey(name: 'user_notification_id') @Default(0) int userNotificationId,
    @JsonKey(name: 'createdAt') @Default('') String createdAt,
    @JsonKey(name: 'updatedAt') @Default('') String updatedAt,
  }) = _Notification;

  factory Notification.fromJson(Map<String, dynamic> json) => _$NotificationFromJson(json);
}

@freezed 
class NotificationData with _$NotificationData {
  const factory NotificationData({
    @JsonKey(name: 'type') @Default('') String type,
    @JsonKey(name: 'order_id') @Default(0) int orderId,
    @JsonKey(name: 'order_code') @Default('') String orderCode,
    @JsonKey(name: 'user_id') @Default(0) int userId,
    @JsonKey(name: 'user_name') @Default('') String userName,
    @JsonKey(name: 'totalPrice') @Default('') String totalPrice,
  }) = _NotificationData;

  factory NotificationData.fromJson(Map<String, dynamic> json) => _$NotificationDataFromJson(json);
}