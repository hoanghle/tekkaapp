import 'dart:ui';

import 'package:tekka_flutter_project/core/constants/ui_values.dart';

enum VoucherStatus {
  active,
  inactive,
  usedUp,
  expired,
  notStarted,
}

extension VoucherStatusX on VoucherStatus {
  String get label {
    switch (this) {
      case VoucherStatus.active:
        return "Đang hoạt động";
      case VoucherStatus.inactive:
        return "Vô hiệu hóa";
      case VoucherStatus.usedUp:
        return "Đã sử dụng hết";
      case VoucherStatus.expired:
        return "Hết hạn";
      case VoucherStatus.notStarted:
        return "Chưa bắt đầu";
    }
  }

  ({
    Color backgroundColor,
    Color textColor,
    String label,
  }) get uiData {
    switch (this) {
      case VoucherStatus.active:
        return (
          backgroundColor: AppColor.primaryColor.withOpacity(0.2),
          textColor: AppColor.primaryColor,
          label: label,
        );

      case VoucherStatus.inactive:
        return (
          backgroundColor: AppColor.alertColor.withOpacity(0.2),
          textColor: AppColor.alertColor,
          label: label,
        );

      case VoucherStatus.notStarted:
        return (
          backgroundColor: AppColor.orangeColor.withOpacity(0.2),
          textColor: AppColor.orangeColor,
          label: label,
        );

      case VoucherStatus.expired:
        return (
          backgroundColor: AppColor.greyD9Color,
          textColor: AppColor.greyIconColor,
          label: label,
        );

      case VoucherStatus.usedUp:
        return (
          backgroundColor: AppColor.tealColor.withOpacity(0.2),
          textColor: AppColor.tealColor,
          label: label,
        );
    }
  }

  /// Parse từ string → enum
  static VoucherStatus fromString(String raw) {
    switch (raw) {
      case "active":
        return VoucherStatus.active;
      case "inactive":
        return VoucherStatus.inactive;
      case "used_up":
        return VoucherStatus.usedUp;
      case "expired":
        return VoucherStatus.expired;
      case "not_started":
        return VoucherStatus.notStarted;
      default:
        throw Exception("Unknown voucher status: $raw");
    }
  }

  /// Chuyển enum → string để gửi API
  String get rawValue {
    switch (this) {
      case VoucherStatus.active:
        return "active";
      case VoucherStatus.inactive:
        return "inactive";
      case VoucherStatus.usedUp:
        return "used_up";
      case VoucherStatus.expired:
        return "expired";
      case VoucherStatus.notStarted:
        return "not_started";
    }
  }
}
