import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/utils/login_helper.dart';
import 'package:tekka_flutter_project/widgets/product-detail/description.dart';
import 'package:tekka_flutter_project/widgets/product-detail/overview.dart';
import 'package:tekka_flutter_project/widgets/product-detail/specifications.dart';
import '../../../../core/constants/ui_values.dart';
import '../../../../core/services/session_data.dart';
import '../../../../models/cart/cart_item_model.dart';
import '../../../../models/product_review/review_stats_model.dart';
import '../../../../usecases/review_usecase.dart';
import '../../../../widgets/header_action_buttons.dart';
import '../../../../widgets/product-detail/bottom_action.dart';
import '../../../../widgets/product-detail/recommend.dart';
import '../../../../widgets/product-detail/variant_selection_sheet.dart';
import '../../cart/bloc/cart_bloc.dart';
import '../../order/bloc/favorite_bloc.dart';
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
  final ValueNotifier<ReviewStats?> _reviewStatsNotifier = ValueNotifier<ReviewStats?>(null);

  @override
  void initState() {
    super.initState();
    if (SessionData.mine != null) {
      context.read<FavoriteBloc>().add(FavoriteEvent.checkFavoriteStatus(widget.id));
    }
    _loadReviewStats();
  }

  void _loadReviewStats() {
    ReviewUseCase().getReviewStars(widget.id).then((stats) {
      _reviewStatsNotifier.value = stats;
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _reviewStatsNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: AppColor.greyBorderColor,
        body: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            BlocBuilder<ProductBloc, ProductState>(
              builder: (context, state) {
                if (state is Loading) {
                  return const Center(child: CircularProgressIndicator(
                    color: AppColor.primaryColor,
                  ));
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
                    allPrices.add(p.minVariantPrice);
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
                          child: ValueListenableBuilder<ReviewStats?>(
                            valueListenable: _reviewStatsNotifier,
                            builder: (context, reviewStats, _) {
                              final totalReviews = reviewStats?.ratingCounts.values.fold(0, (sum, count) => sum + count) ?? 0;
                              
                              return Overview(
                                mainImage:
                                    allImages.isNotEmpty ? allImages.first : '',
                                thumbnails: allImages,
                                thumbnailLabels: allLabels,
                                thumbnailPrices: allPrices,
                                name: p.name,
                                price: displayPrice,
                                discount: p.discount,
                                rating: p.totalScore,
                                reviewsCount: totalReviews,
                                soldText: (p.totalSold).toString(),
                              );
                            },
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
      ),
      bottomNavigationBar: BlocBuilder<ProductBloc, ProductState>(
          builder: (context, state) {
            if (state is! ProductDetail) {
              return const SizedBox.shrink();
            }

            final product = state.product;
            final hasVariants =
                product.variants != null && product.variants!.isNotEmpty;

            return BlocConsumer<FavoriteBloc, FavoriteState>(
              listener: (context, favoriteState) {
                if (favoriteState is FavoriteError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(favoriteState.message),
                      backgroundColor: Colors.red,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              },
              builder: (context, favoriteState) {
                final isFavorited = favoriteState is FavoriteLoaded &&
                    favoriteState.favoritedProductIds.contains(product.id);

                return BottomAction(
                  isFavorited: isFavorited,
                  onFavorite: () {
                    if (SessionData.mine == null) {
                      showLoginRequiredDialog(context, onLogin: () {
                        context.pushNamed('login-page');
                      });
                    } else {
                      context.read<FavoriteBloc>().add(
                        FavoriteEvent.toggleFavorite(product.id),
                      );

                      final message = isFavorited
                          ? 'Đã bỏ yêu thích'
                          : 'Đã thêm vào yêu thích';
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(message),
                          backgroundColor: Colors.green,
                          duration: const Duration(seconds: 2),
                        ),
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
                    final cartState = context.read<CartBloc>().state;
                    final cartItems = cartState.when(
                      initial: () => <CartItem>[],
                      loading: () => <CartItem>[],
                      loaded: (items, selectedIds) => items,
                      error: (msg) => <CartItem>[],
                    );
                    
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (sheetContext) => VariantSelectionSheet(
                        variants: product.variants!,
                        cartItems: cartItems,
                        productId: product.id,
                        productDiscount: product.discount,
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
                    final cartState = context.read<CartBloc>().state;
                    final cartItems = cartState.when(
                      initial: () => <CartItem>[],
                      loading: () => <CartItem>[],
                      loaded: (items, selectedIds) => items,
                      error: (msg) => <CartItem>[],
                    );
                    
                    final existingItem = cartItems.firstWhere(
                      (item) => item.productId == product.id && item.variantId == null,
                      orElse: () => const CartItem(),
                    );
                    
                    final quantityInCart = existingItem.quantity;
                    final stockAmount = product.amount;
                    
                    if (quantityInCart >= stockAmount) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Đã đủ số lượng trong giỏ hàng'),
                          backgroundColor: Colors.orange,
                        ),
                      );
                      return;
                    }
                    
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
            );
          },
        ),
    );
  }
}
