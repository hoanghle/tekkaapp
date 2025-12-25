import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/main/order/bloc/favorite_bloc.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';
import 'package:tekka_flutter_project/widgets/product_card_horizontal.dart';

class FavoritePage extends StatefulWidget {
  const FavoritePage({super.key});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  @override
  void initState() {
    super.initState();
    context.read<FavoriteBloc>().add(const FavoriteEvent.loadUserFavorites());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: const MyAppBar(),
      body: Padding(
        padding: AppPadding.pageHorizontalPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "YÊU THÍCH",
              style: AppTextStyle.headerStyle,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: BlocBuilder<FavoriteBloc, FavoriteState>(
                builder: (context, state) {
                  if (state is FavoriteLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColor.primaryColor,
                      ),
                    );
                  }
                  
                  if (state is FavoriteError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 64,
                            color: AppColor.alertColor,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            state.message,
                            style: AppTextStyle.contentStyle.copyWith(
                              color: AppColor.alertColor,
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  
                  if (state is FavoriteLoaded) {
                    final favoriteProducts = state.favoriteProducts;
                    
                    if (favoriteProducts == null || favoriteProducts.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.favorite_border,
                              size: 64,
                              color: AppColor.greyIconColor,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Chưa có sản phẩm yêu thích',
                              style: AppTextStyle.contentStyle.copyWith(
                                color: AppColor.greyIconColor,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.separated(
                      itemCount: favoriteProducts.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final product = favoriteProducts[index];
                        return ProductCardHorizontal(
                          name: product.name,
                          imageUrl: product.imageUrl ?? '',
                          price: product.price,
                          rating: product.totalScore,
                          sold: product.totalSold,
                          discount: product.discount,
                          onTap: () async {
                            final bool shouldRefresh = await context.pushNamed(
                              "product-detail-page",
                              pathParameters: {"id": product.id.toString()},
                            ) ?? false;
                            
                            if (shouldRefresh && mounted) {
                              context.read<FavoriteBloc>().add(
                                const FavoriteEvent.loadUserFavorites(),
                              );
                            }
                          },
                        );
                      },
                    );
                  }
                  return const Center(
                    child: Text('Chưa có sản phẩm yêu thích'),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
