import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/utils/login_helper.dart';
import 'package:tekka_flutter_project/widgets/product-detail/description.dart';
import 'package:tekka_flutter_project/widgets/product-detail/overview.dart';
import 'package:tekka_flutter_project/widgets/product-detail/specifications.dart';
import '../../../../core/constants/ui_values.dart';
import '../../../../core/services/session_data.dart';
import '../../../../widgets/header_action_buttons.dart';
import '../../../../widgets/product-detail/bottom_action.dart';
import '../../../../widgets/product-detail/recommend.dart';
import '../../../../widgets/product-detail/variant_selection_sheet.dart';
import '../../cart/bloc/cart_bloc.dart';
import '../../product_review/presentation/review_section.dart';
import '../bloc/product_bloc.dart';
import 'comment/comment_section.dart';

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
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColor.greyBorderColor,
        body: Stack(
          clipBehavior: Clip.none,
          children: [
            BlocBuilder<ProductBloc, ProductState>(
              builder: (context, state) {
                if (state is Loading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is ProductDetail) {
                  final p = state.product;

                  final List<String> allImages = [];
                  final List<String> allLabels = [];
                  final List<int> allPrices = [];

                  final hasVariants =
                      p.variants != null && p.variants!.isNotEmpty;

                  if (p.imageUrl != null && p.imageUrl!.isNotEmpty) {
                    allImages.add(p.imageUrl!);
                    allLabels.add('Sản phẩm');
                    allPrices.add(p.price);
                  }

                  if (hasVariants) {
                    for (var variant in p.variants!) {
                      if (variant.imageUrl != null &&
                          variant.imageUrl!.isNotEmpty) {
                        allImages.add(variant.imageUrl!);

                        final options = variant.options ?? [];
                        final label =
                            options.map((opt) => opt.value ?? '').join('\n');
                        allLabels.add(label.isNotEmpty ? label : 'Variant');

                        allPrices.add(variant.price ?? p.price);
                      }
                    }
                  }
                  final int displayPrice = hasVariants && allPrices.length > 1
                      ? allPrices.skip(1).reduce((a, b) => a < b ? a : b)
                      : p.price;

                  return NotificationListener<OverscrollIndicatorNotification>(
                    onNotification:
                        (OverscrollIndicatorNotification overscroll) {
                      overscroll.disallowIndicator();
                      return true;
                    },
                    child: CustomScrollView(
                      physics: const ClampingScrollPhysics(),
                      slivers: [
                        SliverToBoxAdapter(
                          child: Overview(
                            mainImage:
                                allImages.isNotEmpty ? allImages.first : '',
                            thumbnails: allImages,
                            thumbnailLabels: allLabels,
                            thumbnailPrices: allPrices,
                            name: p.name,
                            price: displayPrice,
                            discount: p.discount,
                            rating: 4.8,
                            reviewsCount: 50,
                            soldText: (p.totalSold).toString(),
                          ),
                        ),
                        const SliverToBoxAdapter(child: SizedBox(height: 8)),
                        if ((p.attributes?.isNotEmpty ?? false))
                          SliverToBoxAdapter(
                            child: Specifications(
                              specs: {
                                for (final a in p.attributes!)
                                  if (a.attribute != null &&
                                      (a.value?.isNotEmpty ?? false))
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
                          child: ReviewSection(productId: p.id),
                        ),
                        const SliverToBoxAdapter(child: SizedBox(height: 8)),
                        if (SessionData.mine != null) ...[
                          SliverToBoxAdapter(
                            child: CommentSection(productId: p.id),
                          ),
                          const SliverToBoxAdapter(child: SizedBox(height: 8)),
                        ],
                        SliverToBoxAdapter(
                          child: Recommend(
                            products: state.relatedProducts
                                .take(6)
                                .map((p) => {
                                      "name": p.name,
                                      "imageUrl": p.imageUrl ?? "",
                                      "price": p.price,
                                      "rating": 4.5,
                                      "sold": p.totalSold,
                                      "discount": p.discount,
                                      "onTap": () {
                                        context.read<ProductBloc>().add(
                                            ProductEvent.getProductById(p.id));
                                      },
                                    })
                                .toList(),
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
            Positioned(
              top: MediaQuery.of(context).padding.top + 6,
              left: 12,
              right: 12,
              child: BlocBuilder<CartBloc, CartState>(
                builder: (context, state) {
                  return HeaderActionButtons(
                    cartLength: state.when(
                      initial: () => 0,
                      loading: () => 0,
                      loaded: (items, selectedIds) => items.length,
                      error: (msg) => 0,
                    ),
                    onBack: () => Navigator.pop(context, true),
                    onCart: () {
                      if (SessionData.mine == null) {
                        showLoginRequiredDialog(context, onLogin: () {
                          context.pushNamed('login-page');
                        });
                      } else {
                        context.pushNamed('cart-page');
                      }
                    },
                  );
                },
              ),
            ),
          ],
        ),
        bottomNavigationBar: BlocBuilder<ProductBloc, ProductState>(
          builder: (context, state) {
            if (state is! ProductDetail) {
              return const SizedBox.shrink();
            }

            final product = state.product;
            final hasVariants =
                product.variants != null && product.variants!.isNotEmpty;

            return BottomAction(
              onFavorite: () {
                if (SessionData.mine == null) {
                  showLoginRequiredDialog(context, onLogin: () {
                    context.pushNamed('login-page');
                  });
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đã thêm vào yêu thích')),
                  );
                }
              },
              onAddToCart: () {
                if (SessionData.mine == null) {
                  showLoginRequiredDialog(context, onLogin: () {
                    context.pushNamed('login-page');
                  });
                } else {
                  final userId = SessionData.mine?.id ?? 0;
                  if (hasVariants) {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (sheetContext) => VariantSelectionSheet(
                        variants: product.variants!,
                        onVariantSelected: (variant, quantity) {
                          context.read<CartBloc>().add(
                                CartEvent.addToCart(
                                  productId: product.id,
                                  variantId: variant.id,
                                  quantity: quantity,
                                  userId: userId,
                                ),
                              );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Đã thêm vào giỏ hàng')),
                          );
                        },
                      ),
                    );
                  } else {
                    context.read<CartBloc>().add(
                          CartEvent.addToCart(
                            productId: product.id,
                            quantity: 1,
                            userId: userId,
                          ),
                        );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Đã thêm vào giỏ hàng ')),
                    );
                  }
                }
              },
            );
          },
        ),
      ),
    );
  }
}
