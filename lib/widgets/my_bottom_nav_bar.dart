import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/core/services/session_data.dart';
import 'package:tekka_flutter_project/models/noti/unread_noti_response.dart';
import 'package:tekka_flutter_project/models/role/user_role.dart';
import 'package:tekka_flutter_project/usecases/noti_usecase.dart';

class MyBottomNavBar extends StatefulWidget {
  final String currentLocation;
  const MyBottomNavBar({super.key, required this.currentLocation});

  @override
  State<MyBottomNavBar> createState() => _MyBottomNavBarState();
}

class _MyBottomNavBarState extends State<MyBottomNavBar> {
  final _iconSize = 24.0;
  final NotiUsecases _notiUsecases = NotiUsecases();
  bool _hasUnreadNoti = false;

  Future<void> _fetchData() async {
    if (SessionData.mine != null) {
      final UnreadNotiResponse? unreadNoti =
          await _notiUsecases.getUnreadNotis();
      if (unreadNoti != null) {
        _hasUnreadNoti = unreadNoti.totalUnreadCount > 0;
      }
    }
  }

  @override
  void initState() {
    _fetchData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = SessionData.mine?.role == UserRole.admin;

    final tabs = <_TabItem>[
      !isAdmin
          ? _TabItem(
              label: "Trang chủ", iconPath: AppString.homeIcon, route: '/home')
          : _TabItem(
              label: "Thống kê",
              iconPath: AppString.statisticsIcon,
              route: '/statistics'),
      _TabItem(
          label: "Danh mục",
          iconPath: AppString.categoryIcon,
          route: '/product'),
      if (SessionData.mine != null)
        _TabItem(
            label: "Đơn hàng", iconPath: AppString.orderIcon, route: '/order'),
      _TabItem(
          label: "Cá nhân", iconPath: AppString.personIcon, route: '/person'),
    ];
    final currentIndex =
        tabs.indexWhere((t) => widget.currentLocation.startsWith(t.route));
    final safeIndex = currentIndex < 0 ? 0 : currentIndex;
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: safeIndex,
      showUnselectedLabels: true,
      selectedFontSize: 12,
      unselectedFontSize: 12,
      backgroundColor: Colors.white,
      unselectedItemColor: AppColor.greyIconColor,
      selectedItemColor: AppColor.primaryColor,
      selectedLabelStyle: const TextStyle(
        fontWeight: FontWeight.w600,
        fontFamily: AppTextStyle.montFont,
      ),
      unselectedLabelStyle: const TextStyle(
        fontWeight: FontWeight.w500,
        fontFamily: AppTextStyle.montFont,
      ),
      onTap: (index) {
        final targetRoute = tabs[index].route;

        if (targetRoute != widget.currentLocation) {
          context.go(targetRoute);
        }
      },
      items: tabs.asMap().entries.map((entry) {
        final index = entry.key;
        final tab = entry.value;
        final isSelected = index == currentIndex;

        final icon = SvgPicture.asset(
          tab.iconPath,
          width: _iconSize,
          height: _iconSize,
          color: isSelected ? AppColor.primaryColor : AppColor.greyIconColor,
        );

        return BottomNavigationBarItem(
          label: tab.label,
          icon: icon,
          activeIcon: icon,
        );
      }).toList(),
    );
  }
}

class _TabItem {
  final String label;
  final String iconPath;
  final String route;

  _TabItem({
    required this.label,
    required this.iconPath,
    required this.route,
  });
}
