import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/usecases/order_usecase.dart';
import 'package:webview_flutter/webview_flutter.dart';

class VnpPaymentPage extends StatefulWidget {
  final String paymentUrl;
  const VnpPaymentPage({
    super.key,
    required this.paymentUrl,
  });

  @override
  State<VnpPaymentPage> createState() => _VnpPaymentPageState();
}

class _VnpPaymentPageState extends State<VnpPaymentPage> {
  late final WebViewController _controller;
  bool _isLoading = true;
  final OrderUsecases _orderUsecases = OrderUsecases();

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
            });
            print('Page started loading: $url');
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
            print('Page finished loading: $url');
          },
          onNavigationRequest: (NavigationRequest request) {
            // Kiểm tra URL return từ VNPAY
            if (request.url.contains(dotenv.env['VNP_RETURN_URL'] ?? '')) {
              // Parse kết quả thanh toán
              _handlePaymentResult(request.url);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
          onWebResourceError: (WebResourceError error) {
            print('Web resource error: ${error.description}');
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.paymentUrl));
  }

  void _handlePaymentResult(String url) async {
    // Parse URL parameters để lấy kết quả thanh toán
    final uri = Uri.parse(url);
    final responseCode = uri.queryParameters['vnp_ResponseCode'];

    if (responseCode == '00') {
      // Thanh toán thành công
      await _orderUsecases.updatePayment(
        orderId: int.parse(uri.queryParameters['vnp_TxnRef'] ?? '0'),
        status: 'PAID',
        vnpResponseCode: responseCode ?? '',
        vnpTransactionNo: uri.queryParameters['vnp_TransactionNo'] ?? '',
        vnpTransactionBankCode: uri.queryParameters['vnp_BankCode'] ?? '',
        vnpPayDate: uri.queryParameters['vnp_PayDate'] ?? '',
        rawData: uri.queryParameters.toString(),
      );
      context.goNamed('order-success-page');
    } else {
      // Thanh toán thất bại
      await _orderUsecases.updatePayment(
        orderId: int.parse(uri.queryParameters['vnp_TxnRef'] ?? '0'),
        status: 'FAILED',
        vnpResponseCode: responseCode ?? '',
        vnpTransactionNo: uri.queryParameters['vnp_TransactionNo'] ?? '',
        vnpTransactionBankCode: uri.queryParameters['vnp_BankCode'] ?? '',
        vnpPayDate: uri.queryParameters['vnp_PayDate'] ?? '',
        rawData: uri.queryParameters.toString(),
      );
      Navigator.pop(context, {'success': false, 'url': url});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thanh toán VNPAY'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            // Hủy thanh toán
            Navigator.pop(context, {'success': false, 'cancelled': true});
          },
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(
                color: AppColor.primaryColor,
              ),
            ),
        ],
      ),
    );
  }
}
