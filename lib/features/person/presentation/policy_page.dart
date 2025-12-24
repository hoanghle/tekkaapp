import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';

class PolicyPage extends StatelessWidget {
  const PolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: const MyAppBar(),
      body: SingleChildScrollView(
        child: Padding(
          padding: AppPadding.pageHorizontalPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Chính sách và điều khoản".toUpperCase(),
                style: AppTextStyle.headerStyle,
              ),
              const SizedBox(height: 24),
              _buildTitle("1. Giới thiệu"),
              const SizedBox(height: 8),
              _buildContent(
                  "Chào mừng bạn đến với Tekka – nền tảng mua bán các sản phẩm điện tử và hỗ trợ người dùng so sánh sản phẩm thông qua AI Agent.\n\nKhi sử dụng ứng dụng, bạn đồng ý tuân thủ các điều khoản và chính sách được nêu dưới đây. Nếu bạn không đồng ý với bất kỳ nội dung nào, vui lòng ngừng sử dụng ứng dụng."),
              const SizedBox(height: 24),
              _buildTitle("2. Phạm vi dịch vụ"),
              const SizedBox(height: 8),
              _buildContent("Ứng dụng Tekka cung cấp các chức năng chính: "),
              const SizedBox(height: 8),
              Column(
                children: [
                  _bulletText("Xem, tìm kiếm và mua các sản phẩm điện tử."),
                  _bulletText("So sánh sản phẩm dựa trên thông tin kỹ thuật."),
                  _bulletText("Gợi ý, tư vấn sản phẩm thông qua AI Agent."),
                  _bulletText(
                      "Quản lý tài khoản, đơn hàng và lịch sử giao dịch."),
                ],
              ),
              const SizedBox(height: 24),
              _buildTitle("3. Tài khoản người dùng"),
              const SizedBox(height: 8),
              Column(
                children: [
                  _bulletText(
                      "Người dùng cần đăng ký tài khoản để sử dụng đầy đủ các chức năng của ứng dụng."),
                  _bulletText(
                      "Bạn có trách nhiệm bảo mật thông tin đăng nhập của mình."),
                  _bulletText(
                      "Mọi hoạt động phát sinh từ tài khoản của bạn đều được xem là do bạn thực hiện."),
                  _bulletText(
                      "Chúng tôi có quyền khóa hoặc hạn chế tài khoản nếu phát hiện hành vi vi phạm điều khoản sử dụng."),
                ],
              ),
              const SizedBox(height: 24),
              _buildTitle("4. Quyền và nghĩa vụ của người dùng"),
              const SizedBox(height: 8),
              _buildContent("Người dùng cam kết: "),
              const SizedBox(height: 8),
              Column(
                children: [
                  _bulletText(
                      "Cung cấp thông tin chính xác khi đăng ký và sử dụng dịch vụ."),
                  _bulletText(
                      "Không sử dụng ứng dụng vào mục đích gian lận, phá hoại hoặc vi phạm pháp luật."),
                  _bulletText(
                      "Không can thiệp trái phép vào hệ thống hoặc dữ liệu của ứng dụng."),
                ],
              ),
              const SizedBox(height: 8),
              _buildContent("Người dùng có quyền: "),
              const SizedBox(height: 8),
              Column(
                children: [
                  _bulletText("Truy cập và sử dụng các dịch vụ của ứng dụng."),
                  _bulletText(
                      "Được bảo mật thông tin cá nhân theo chính sách của chúng tôi."),
                ],
              ),
              const SizedBox(height: 24),
              _buildTitle("5. AI Agent và nội dung so sánh"),
              const SizedBox(height: 8),
              Column(
                children: [
                  _bulletText(
                      "AI Agent được xây dựng nhằm hỗ trợ tư vấn và so sánh sản phẩm dựa trên dữ liệu thu thập được."),
                  _bulletText(
                      "Các kết quả so sánh và gợi ý từ AI chỉ mang tính tham khảo, không phải là cam kết chính xác tuyệt đối."),
                  _bulletText(
                      "Quyết định mua hàng cuối cùng thuộc về người dùng."),
                  _bulletText(
                      "Chúng tôi không chịu trách nhiệm cho các quyết định mua sắm dựa hoàn toàn vào AI Agent."),
                ],
              ),
              const SizedBox(height: 24),
              _buildTitle("6. Giá cả và giao dịch"),
              const SizedBox(height: 8),
              Column(
                children: [
                  _bulletText(
                      "Giá sản phẩm được hiển thị trên ứng dụng có thể thay đổi tùy thời điểm."),
                  _bulletText(
                      "Chúng tôi cố gắng đảm bảo thông tin giá cả chính xác nhưng có thể xảy ra sai sót ngoài ý muốn."),
                  _bulletText(
                      "Trong trường hợp có lỗi, chúng tôi có quyền điều chỉnh hoặc hủy giao dịch và thông báo cho người dùng."),
                ],
              ),
              const SizedBox(height: 24),
              _buildTitle("7. Quyền sở hữu trí tuệ"),
              const SizedBox(height: 8),
              Column(
                children: [
                  _bulletText(
                      "Toàn bộ nội dung, giao diện, mã nguồn và tính năng của ứng dụng thuộc quyền sở hữu của nhóm phát triển [D06 / Lê Huy Hoàng - Phan Xuân Nghi / 2025]."),
                  _bulletText(
                      "Người dùng không được sao chép, chỉnh sửa hoặc phân phối lại khi chưa có sự cho phép."),
                ],
              ),
              const SizedBox(height: 24),
              _buildTitle("8. Giới hạn trách nhiệm"),
              const SizedBox(height: 8),
              Column(
                children: [
                  _bulletText(
                      "Ứng dụng được cung cấp với mục đích học tập và nghiên cứu."),
                  _bulletText(
                      "Trong phạm vi cho phép của pháp luật, trách nhiệm của chúng tôi được giới hạn ở mức tối đa có thể."),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bulletText(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 0, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '• ',
            style: TextStyle(fontSize: 18),
          ),
          Expanded(
            child: Text(
              text,
              style: AppTextStyle.contentStyle,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(String content) {
    return Text(
      content,
      style: AppTextStyle.contentStyle,
    );
  }

  Widget _buildTitle(String title) {
    return Text(
      title,
      style: AppTextStyle.lableStyle.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
