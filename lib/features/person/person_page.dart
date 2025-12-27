import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/core/services/session_data.dart';
import 'package:tekka_flutter_project/models/role/user_role.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';

class PersonPage extends StatelessWidget {
  final UserRole userRole;
  const PersonPage({
    super.key,
    required this.userRole,
  });

  @override
  Widget build(BuildContext context) {
    final Map<UserRole, List<PersonOption>> roleOptions = {
      UserRole.customer: [
        PersonOption(
          title: 'Thay đổi thông tin cá nhân',
          onTap: () {
            context.pushNamed('profile-page', extra: SessionData.mine);
          },
        ),
        PersonOption(
            title: 'Địa điểm giao hàng',
            onTap: () {
              context.pushNamed('address-page');
            }),
        PersonOption(
          title: 'Kho Voucher',
          onTap: () {
            context.pushNamed('voucher-page');
          },
        ),
        PersonOption(
          title: 'Yêu thích',
          onTap: () {
            context.pushNamed('favorite-page');
          },
        ),
        PersonOption(
          title: 'Đổi mật khẩu',
          onTap: () {
            context.pushNamed('change-password-page');
          },
        ),
        PersonOption(
          title: "Chính sách và điều khoản",
          onTap: () {
            context.pushNamed('policy-page');
          },
        ),
        PersonOption(
          title: "Hỗ trợ",
          onTap: () {
            context.pushNamed('support-page');
          },
        ),
        PersonOption(
          title: 'Đăng xuất',
          onTap: () {
            _showWarningLogoutDialog(context);
          },
          hasArrowRight: false,
        ),
      ],
      UserRole.admin: [
        PersonOption(
          title: 'Quản lý người dùng',
          onTap: () {
            context.pushNamed('user-management-page');
          },
        ),
        PersonOption(
          title: 'Quản lý danh mục',
          onTap: () {
            context.pushNamed('category-management-page');
          },
        ),
        PersonOption(
          title: 'Quản lý sản phẩm',
          onTap: () {
            context.pushNamed('product-manager-page');
          },
        ),
        PersonOption(
          title: 'Quản lý thông số kỹ thuật',
          onTap: () {
            context.pushNamed('attribute-management-page');
          },
        ),
        PersonOption(
          title: 'Quản lý voucher',
          onTap: () {
            context.pushNamed('voucher-management-page');
          },
        ),
        PersonOption(
          title: 'Quản lý banner',
          onTap: () {
            context.pushNamed('banner-management-page');
          },
        ),
        PersonOption(
          title: 'Quản lý thông báo',
          onTap: () {
            context.pushNamed('noti-management-page');
          },
        ),
        PersonOption(
          title: 'Đăng xuất',
          onTap: () {
            SessionData.logout();
            context.goNamed('login-page');
          },
          hasArrowRight: false,
        ),
      ],
    };
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColor.whiteColor,
        body: SingleChildScrollView(
          child: Padding(
            padding: AppPadding.pageHorizontalPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 50),
                const Text("CÁ NHÂN", style: AppTextStyle.headerStyle),
                const SizedBox(height: 32),
                SessionData.mine != null
                    ? _buildAuthorizedSection(context, roleOptions)
                    : _buildUnauthorizedSection(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOptionItem({
    required String label,
    bool hasArrowRight = true,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        width: double.infinity,
        height: 50,
        decoration: BoxDecoration(
          borderRadius: AppBoxDecoration.buttonBorderRadius,
          color: AppColor.primaryColor.withOpacity(0.2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: AppTextStyle.contentStyle,
            ),
            if (hasArrowRight)
              Image.asset(
                AppString.arrowRight,
                width: 24,
                height: 24,
              ),
          ],
        ),
      ),
    );
  }

  _buildAuthorizedSection(
    BuildContext context,
    Map<UserRole, List<PersonOption>> roleOptions,
  ) {
    final currentRole = SessionData.mine?.role ?? UserRole.customer;
    final options = roleOptions[currentRole] ?? [];

    return Column(
      children: [
        Center(
          child: Column(
            children: [
              Image.asset(
                AppString.userDefaultAvatar,
                height: 100,
                width: 100,
              ),
              const SizedBox(height: 4),
              Text(
                SessionData.mine?.username ?? "",
                style: AppTextStyle.montStyle.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                SessionData.mine?.role == UserRole.customer
                    ? "Khách hàng"
                    : "Admin",
                style: AppTextStyle.montStyle.copyWith(
                  color: AppColor.greyIconColor,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        Column(
          children: List.generate(
            options.length,
            (index) {
              final item = options[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildOptionItem(
                  label: item.title,
                  hasArrowRight: item.hasArrowRight,
                  onTap: item.onTap,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  _buildUnauthorizedSection(BuildContext context) {
    return Column(
      children: [
        _buildOptionItem(
          label: "Chính sách và điều khoản",
          onTap: () => context.pushNamed('policy-page'),
        ),
        const SizedBox(height: 16),
        _buildOptionItem(
          label: "Hỗ trợ",
          onTap: () => context.pushNamed('support-page'),
        ),
        const SizedBox(height: 16),
        _buildOptionItem(
          label: "Đăng nhập",
          onTap: () => context.pushNamed('login-page'),
        ),
      ],
    );
  }

  void _showWarningLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
            side: const BorderSide(
              color: AppColor.primaryColor,
              width: 1.0,
            ),
          ),
          insetPadding: AppPadding.pageHorizontalPadding,
          child: Container(
            padding: AppPadding.pageHorizontalPadding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20.0),
              color: Colors.white,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: AppColor.primaryColor),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ),
                Center(
                  child: Text(
                    "THÔNG BÁO",
                    style: AppTextStyle.titleStyle.copyWith(
                      fontSize: 20,
                      color: AppColor.primaryColor,
                    ),
                  ),
                ),
                const SizedBox(height: 16.0),
                Text(
                  "Bạn có chắc chắn muốn đăng xuất không?",
                  style: AppTextStyle.contentStyle.copyWith(
                    fontSize: 16.0,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: MyButton(
                        width: 100.0,
                        label: "Hủy",
                        buttonColor: AppColor.primaryColor,
                        onTap: () {
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                    const SizedBox(width: 16.0),
                    Expanded(
                      child: MyButton(
                        width: 100.0,
                        label: "Xác nhận",
                        onTap: () {
                          SessionData.logout();
                          context.goNamed('login-page');
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16.0),
              ],
            ),
          ),
        ),
    );
  }
}

class PersonOption {
  final String title;
  final bool hasArrowRight;
  final VoidCallback onTap;

  PersonOption({
    required this.title,
    required this.onTap,
    this.hasArrowRight = true,
  });
}
