import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: const MyAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Hỗ trợ".toUpperCase(),
              style: AppTextStyle.headerStyle,
            ),
            const SizedBox(height: 24),
            _sectionTitle('Giới thiệu'),
            _paragraph(
              'Trang Hỗ trợ được tạo ra nhằm giúp người dùng giải đáp thắc mắc và '
              'xử lý các vấn đề phát sinh trong quá trình sử dụng ứng dụng.',
            ),
            const SizedBox(height: 16),
            _sectionTitle('Các vấn đề thường gặp'),
            _supportItem(
              context: context,
              title: 'Tài khoản & đăng nhập',
              bullets: [
                'Không đăng nhập được vào tài khoản',
                'Quên mật khẩu',
                'Thông tin tài khoản hiển thị không chính xác',
              ],
              note:
                  'Người dùng có thể sử dụng chức năng Quên mật khẩu hoặc đăng xuất '
                  'và đăng nhập lại. Nếu vấn đề vẫn tiếp diễn, vui lòng liên hệ bộ phận hỗ trợ.',
            ),
            _supportItem(
              context: context,
              title: 'Tìm kiếm & so sánh sản phẩm',
              bullets: [
                'Không tìm thấy sản phẩm mong muốn',
                'Kết quả so sánh chưa phù hợp',
                'AI Agent phản hồi chưa chính xác',
              ],
              note:
                  'AI Agent chỉ hỗ trợ tư vấn và so sánh dựa trên dữ liệu hiện có. '
                  'Kết quả mang tính tham khảo.',
            ),
            _supportItem(
              context: context,
              title: 'Đặt hàng & thanh toán',
              bullets: [
                'Không tạo được đơn hàng',
                'Thanh toán thất bại hoặc bị gián đoạn',
                'Trạng thái đơn hàng chưa được cập nhật',
              ],
              note: 'Vui lòng kiểm tra kết nối mạng và thông tin thanh toán. '
                  'Hệ thống sẽ tự động đồng bộ lại khi ổn định.',
            ),
            _supportItem(
              context: context,
              title: 'Đơn hàng & giao dịch',
              bullets: [
                'Không xem được lịch sử đơn hàng',
                'Trạng thái đơn hàng hiển thị chậm',
                'Thông tin đơn hàng chưa chính xác',
              ],
              note:
                  'Một số dữ liệu có thể cập nhật chậm do hệ thống hoặc kết nối mạng.',
            ),
            const SizedBox(height: 16),
            _sectionTitle('Câu hỏi thường gặp'),
            _faqItem(
              context: context,
              question:
                  'AI Agent có thay thế hoàn toàn việc tư vấn mua hàng không?',
              answer:
                  'Không. AI Agent chỉ hỗ trợ tham khảo và không thay thế quyết định của người dùng.',
            ),
            _faqItem(
              context: context,
              question: 'Thông tin sản phẩm có luôn chính xác không?',
              answer:
                  'Chúng tôi cố gắng cập nhật thông tin chính xác nhất, tuy nhiên có thể xảy ra sai sót.',
            ),
            _faqItem(
              context: context,
              question: 'Ứng dụng có thu phí không?',
              answer:
                  'Hiện tại ứng dụng được xây dựng phục vụ mục đích học tập và nghiên cứu.',
            ),
            const SizedBox(height: 16),
            _sectionTitle('Liên hệ hỗ trợ'),
            _paragraph('Email: tekkaapp2025@gmail.com'),
            _paragraph('Hotline: 0123 456 789'),
            _paragraph('Thời gian hỗ trợ: Giờ hành chính (8h - 22h)'),
            const SizedBox(height: 24),
            Center(
              child: Text(
                'Cảm ơn bạn đã sử dụng ứng dụng!',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: AppTextStyle.lableStyle.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _paragraph(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: AppTextStyle.contentStyle,
      ),
    );
  }

  Widget _supportItem({
    required BuildContext context,
    required String title,
    required List<String> bullets,
    required String note,
  }) {
    return Theme(
      data: Theme.of(context).copyWith(
        dividerColor: Colors.transparent,
      ),
      child: ExpansionTile(
        title: Text(
          title,
          style:
              AppTextStyle.contentStyle.copyWith(fontWeight: FontWeight.w600),
        ),
        childrenPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        children: [
          ...bullets.map(_bulletText),
          const SizedBox(height: 8),
          Text(
            note,
            style: AppTextStyle.contentStyle.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _faqItem({
    required BuildContext context,
    required String question,
    required String answer,
  }) {
    return Theme(
      data: Theme.of(context).copyWith(
        dividerColor: Colors.transparent,
      ),
      child: ExpansionTile(
        title: Text(question,
            style: AppTextStyle.contentStyle
                .copyWith(fontWeight: FontWeight.w600)),
        childrenPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          Text(
            answer,
            style: AppTextStyle.contentStyle.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _bulletText(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(fontSize: 16)),
          Expanded(
            child: Text(
              text,
              style:
                  AppTextStyle.contentStyle.copyWith(fontSize: 14, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
