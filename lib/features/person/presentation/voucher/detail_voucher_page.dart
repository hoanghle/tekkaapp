import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:intl/intl.dart';
import 'package:tekka_flutter_project/core/configs/api/api_urls.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/core/services/api_service.dart';
import 'package:tekka_flutter_project/models/product/product_model.dart';
import 'package:tekka_flutter_project/models/voucher/detailed_product_voucher.dart';
import 'package:tekka_flutter_project/models/voucher/voucher.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';

class DetailedVoucherPage extends StatefulWidget {
  final Voucher voucher;
  const DetailedVoucherPage({super.key, required this.voucher});

  @override
  State<DetailedVoucherPage> createState() => _DetailedVoucherPageState();
}

class _DetailedVoucherPageState extends State<DetailedVoucherPage> {
  List<DetailedProductVoucher> products = [];

  @override
  void initState() {
    _loadProducts();
    super.initState();
  }

  Future<void> _loadProducts() async {
    final fetchedProducts = await _fetchProducts();
    setState(() {
      products = fetchedProducts;
    });
  }

  @override
  Widget build(BuildContext context) {
    final productNames = products.map((p) => p.productName).join(', ');
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: const MyAppBar(),
      body: Padding(
        padding: AppPadding.pageHorizontalPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Chi tiết voucher".toUpperCase(),
                style: AppTextStyle.headerStyle),
            const SizedBox(height: 24),
            _buildContent(
              title: "Chương trình",
              content: widget.voucher.name,
            ),
            _buildContent(
              title: "Mã voucher",
              content: widget.voucher.code,
            ),
            _buildContent(
              title: "Thời gian",
              content:
                  "${DateFormat("dd/MM/yyyy HH:mm").format(widget.voucher.timeStart)} - ${DateFormat("dd/MM/yyyy HH:mm").format(widget.voucher.timeEnd)}",
            ),
            _buildContent(
                title: "Giá trị đơn hàng tối thiểu để sử dụng voucher",
                content:
                    "${NumberFormat("#,###", "vi_VN").format(widget.voucher.minOrderValue)}đ"),
            if (widget.voucher.maxDiscount != 0)
              _buildContent(
                  title: "Giảm giá tối đa",
                  content:
                      "${NumberFormat("#,###", "vi_VN").format(widget.voucher.maxDiscount)}đ"),
            _buildContent(
              title: "Phạm vi sử dụng",
              content: widget.voucher.applyScope == "all"
                  ? "Toàn bộ ngành hàng"
                  : "Sản phẩm: $productNames",
            ),
            _buildContent(
              title: "Mô tả",
              content: widget.voucher.description,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent({
    required String title,
    required String content,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyle.subTitleStyle,
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: AppTextStyle.contentStyle.copyWith(
            fontWeight: FontWeight.normal,
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Future<List<DetailedProductVoucher>> _fetchProducts() async {
    try {
      if (widget.voucher.appliedProducts.isNotEmpty &&
          widget.voucher.applyScope == "specific") {
        final Response response = await ApiService()
            .get(ApiUrls().apiGetProductsInVoucher(widget.voucher.id));
        final Map<String, dynamic> data = json.decode(response.body);
        if (data["success"] == true) {
          return (data["data"] as List)
              .map((e) => DetailedProductVoucher.fromJson(e))
              .toList();
        } else {
          return [];
        }
      } else {
        return [];
      }
    } catch (e) {
      print("Error at _fetchProducts: $e");
      return [];
    }
  }
}
