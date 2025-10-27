import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tekka_flutter_project/widgets/product-detail/description.dart';
import 'package:tekka_flutter_project/widgets/product-detail/overview.dart';
import 'package:tekka_flutter_project/widgets/product-detail/specifications.dart';
import 'dart:async';
import '../../../core/constants/ui_values.dart';
import '../../../widgets/header_action_buttons.dart';
import '../../../widgets/product-detail/bottom_action.dart';
import '../../../widgets/product-detail/recommend.dart';
import 'bloc/category_bloc.dart';

class ProductDetailPage extends StatefulWidget {
  final int id;
  const ProductDetailPage({super.key, required this.id});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.greyBorderColor,
      body: Stack(
        clipBehavior: Clip.none,
        children: [
          BlocBuilder<CategoryBloc, CategoryState>(
            builder: (context, state) {
              if (state is Loading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is ProductDetail) {
                final p = state.product;
                return NotificationListener<OverscrollIndicatorNotification>(
                  onNotification: (OverscrollIndicatorNotification overscroll) {
                    overscroll.disallowIndicator();
                    return true;
                  },
                  child: CustomScrollView(
                    physics: const ClampingScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(
                        child: Overview(
                          mainImage: p.imageUrl ?? '',
                          thumbnails: [p.imageUrl ?? ''],
                          name: p.name,
                          price: p.price,
                          discount: p.discount ?? 0,
                          rating: 4.8, // tạm thời
                          reviewsCount: 50, // tạm
                          soldText: (p.totalSold ?? 0).toString(),
                        ),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 8)),
                      if ((p.attributes?.isNotEmpty ?? false))
                        SliverToBoxAdapter(
                          child: Specifications(
                            specs: {

                              for (final a in p.attributes!)
                                if (a.attribute != null && (a.value?.isNotEmpty ?? false))
                                  a.attribute!.name: a.value!,
                            },
                          ),
                        ),

                      const SliverToBoxAdapter(child: SizedBox(height: 8)),
                      if (p.description != null && p.description!.isNotEmpty)
                        SliverToBoxAdapter(
                          child: Description(description: p.description!),
                        ),
                      const SliverToBoxAdapter(child: SizedBox(height: 8)),
                      SliverToBoxAdapter(
                        child: Recommend(
                          products: const [], // sau này m có thể load từ API “related”
                        ),
                      ),
                    ],
                  ),
                );
              }

              if (state is Error) {
                return Center(
                  child: Text(
                    state.message,
                    style: const TextStyle(color: Colors.red),
                  ),
                );
              }

              return const Center(child: Text("Đang tải sản phẩm..."));
            },
          ),

          // nút back + cart
          Positioned(
            top: MediaQuery.of(context).padding.top + 6,
            left: 12,
            right: 12,
            child: HeaderActionButtons(
              onBack: () => Navigator.pop(context),
              onCart: () => print('Go to cart'),
            ),
          ),
        ],
      ),

      bottomNavigationBar: BottomAction(
        onFavorite: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã thêm vào yêu thích')),
        ),
        onAddToCart: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã thêm vào giỏ hàng 🛒')),
        ),
      ),



    );
  }
}
