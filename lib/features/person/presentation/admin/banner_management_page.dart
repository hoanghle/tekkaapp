import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/main/category/bloc/category_bloc.dart' as category_bloc;
import 'package:tekka_flutter_project/features/person/logic/banner_management/banner_management_bloc.dart';
import 'package:tekka_flutter_project/models/banner/banner_model.dart';
import 'package:tekka_flutter_project/models/category/category_model.dart';
import 'package:tekka_flutter_project/models/product/product_model.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/features/person/presentation/admin/widgets/create_banner_dialog.dart';
import 'package:tekka_flutter_project/features/person/presentation/admin/widgets/edit_banner_dialog.dart';
import 'package:tekka_flutter_project/features/person/presentation/admin/widgets/product_selection_dialog.dart';

class BannerManagementPage extends StatefulWidget {
  const BannerManagementPage({super.key});

  @override
  State<BannerManagementPage> createState() => _BannerManagementPageState();
}

class _BannerManagementPageState extends State<BannerManagementPage> {
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) =>
              BannerManagementBloc()..add(const BannerManagementEvent.started()),
        ),
        BlocProvider(
          create: (context) =>
              category_bloc.CategoryBloc()..add(const category_bloc.CategoryEvent.getAllCategories()),
        ),
      ],
      child: Scaffold(
        backgroundColor: AppColor.whiteColor,
        appBar: const MyAppBar(),
        body: Padding(
          padding: AppPadding.pageHorizontalPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Quản lý banner".toUpperCase(),
                style: AppTextStyle.headerStyle,
              ),
              const SizedBox(height: 24),
              Expanded(
                child: BlocConsumer<BannerManagementBloc, BannerManagementState>(
                  listener: (context, state) {
                    if (state is Loaded && state.message != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(state.message!)),
                      );
                    }

                    if (state is Error) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(state.errorMessage)),
                      );
                    }
                  },
                  builder: (context, state) {
                    if (state is Loading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColor.primaryColor,
                        ),
                      );
                    }
                    
                    if (state is Loaded) {
                      return _buildBannerList(state.banners);
                    }
                    
                    if (state is LoadedProducts) {
                      return _buildBannerList(state.banners);
                    }
                    
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: Builder(
          builder: (context) {
            return Container(
              height: 70,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xffD1D1D6).withOpacity(0.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 2,
                    blurRadius: 2,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: BlocBuilder<BannerManagementBloc, BannerManagementState>(
                      builder: (context, state) {
                        int bannerCount = 0;
                        if (state is Loaded) {
                          bannerCount = state.banners.length;
                        } else if (state is LoadedProducts) {
                          bannerCount = state.banners.length;
                        }
                        
                        const int maxBanners = 5;
                        bool isMaxReached = bannerCount >= maxBanners;
                        
                        return MyButton(
                          width: double.infinity,
                          label: isMaxReached 
                              ? "Đã đạt giới hạn ($maxBanners banners)" 
                              : "Tạo banner mới",
                          onTap: isMaxReached 
                              ? null 
                              : () {
                                  _showCreateBannerDialog(context);
                                },
                          height: 40,
                          buttonColor: isMaxReached 
                              ? AppColor.greyContentColor 
                              : AppColor.primaryColor,
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBannerList(List<BannerModel> banners) {
    if (banners.isEmpty) {
      return Center(
        child: Text(
          "Chưa có banner nào",
          style: AppTextStyle.contentStyle.copyWith(
            color: AppColor.greyContentColor,
          ),
        ),
      );
    }

    return ReorderableListView.builder(
      itemCount: banners.length,
      onReorder: (oldIndex, newIndex) {
        if (oldIndex < newIndex) {
          newIndex -= 1;
        }
        final updatedBanners = List<BannerModel>.from(banners);
        final item = updatedBanners.removeAt(oldIndex);
        updatedBanners.insert(newIndex, item);

        final bannerOrders = updatedBanners.asMap().entries.map((entry) {
          return {
            'id': entry.value.id,
            'display_order': entry.key,
          };
        }).toList();

        context.read<BannerManagementBloc>().add(
              BannerManagementEvent.reorderBanners(bannerOrders),
            );
      },
      itemBuilder: (context, index) {
        final banner = banners[index];
        return _buildBannerCard(context, banner, index);
      },
    );
  }

  Widget _buildBannerCard(BuildContext context, BannerModel banner, int index) {
    return Container(
      key: ValueKey(banner.id),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColor.primaryColor,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    banner.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.montStyle.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: banner.type == 'none'
                        ? Colors.grey
                        : AppColor.primaryColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _getBannerTypeLabel(banner.type),
                    style: AppTextStyle.contentStyle.copyWith(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      banner.imageUrl,
                      height: 120,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 120,
                          color: Colors.grey[300],
                          child: const Icon(Icons.broken_image, size: 48),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: AppColor.primaryColor),
                      onPressed: () {
                        _showEditBannerDialog(context, banner);
                      },
                    ),
                    const SizedBox(height: 6),
                    IconButton(
                      icon: const Icon(Icons.delete, color: AppColor.alertColor),
                      onPressed: () {
                        _showDeleteDialog(context, banner);
                      },
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),

          ],
        ),
      ),
    );
  }

  String _getBannerTypeLabel(String type) {
    switch (type) {
      case 'product':
        return 'Sản phẩm';
      case 'category':
        return 'Danh mục';
      case 'product_search':
        return 'Tìm kiếm';
      case 'external_url':
        return 'Link ngoài';
      default:
        return 'Không';
    }
  }

  void _showCreateBannerDialog(BuildContext context) {
    final bloc = context.read<BannerManagementBloc>();
    final categoryBloc = context.read<category_bloc.CategoryBloc>();
    
    // Lấy categories từ state
    List<Category> categories = [];
    final categoryState = categoryBloc.state;
    if (categoryState is category_bloc.LoadedCategories) {
      categories = categoryState.categories;
    }
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return CreateBannerDialog(
          categories: categories,
          onSelectProduct: () => _showProductSelectionDialog(context, bloc),
          onCreateBanner: ({
            required String title,
            required File imageFile,
            required String type,
            String? linkValue,
          }) {
            bloc.add(
              BannerManagementEvent.createBanner(
                title: title,
                imageFile: imageFile,
                type: type,
                linkValue: linkValue,
                displayOrder: 0,
              ),
            );
          },
        );
      },
    );
  }

  void _showEditBannerDialog(BuildContext context, BannerModel banner) {
    final bloc = context.read<BannerManagementBloc>();
    final categoryBloc = context.read<category_bloc.CategoryBloc>();
    
    // Lấy categories từ state
    List<Category> categories = [];
    final categoryState = categoryBloc.state;
    if (categoryState is category_bloc.LoadedCategories) {
      categories = categoryState.categories;
    }
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return EditBannerDialog(
          banner: banner,
          categories: categories,
          onSelectProduct: () => _showProductSelectionDialog(context, bloc),
          onUpdateBanner: ({
            required int id,
            required String title,
            File? imageFile,
            required String type,
            String? linkValue,
            required int displayOrder,
          }) {
            bloc.add(
              BannerManagementEvent.updateBanner(
                id: id,
                title: title,
                imageFile: imageFile,
                type: type,
                linkValue: linkValue,
                displayOrder: displayOrder,
              ),
            );
          },
        );
      },
    );
  }
  
  Future<Product?> _showProductSelectionDialog(BuildContext context, BannerManagementBloc bloc) async {
    Product? selectedProduct;
    
    bloc.add(const BannerManagementEvent.getAllProducts());
    
    await showDialog(
      context: context,
      builder: (dialogContext) {
        return BlocProvider.value(
          value: bloc,
          child: ProductSelectionDialog(
            onProductSelected: (product) {
              selectedProduct = product;
            },
          ),
        );
      },
    );
    
    return selectedProduct;
  }

  void _showDeleteDialog(BuildContext context, BannerModel banner) {
    final bloc = context.read<BannerManagementBloc>();
    showDialog(
      context: context,
      builder: (context) {
        return BlocProvider.value(
          value: bloc,
          child: Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.0),
              side: const BorderSide(
                color: AppColor.alertColor,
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
                  const SizedBox(height: 16),
                  Text(
                    "Xác nhận xóa".toUpperCase(),
                    style: AppTextStyle.headerStyle,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Bạn có chắc chắn muốn xóa banner \"${banner.title}\"?",
                    style: AppTextStyle.contentStyle,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: MyButton(
                          label: "Hủy",
                          buttonColor: AppColor.greyContentColor,
                          onTap: () {
                            Navigator.of(context).pop();
                          },
                        ),
                      ),
                      const SizedBox(width: 24.0),
                      Expanded(
                        child: MyButton(
                          label: "Xóa",
                          buttonColor: AppColor.alertColor,
                          onTap: () {
                            bloc.add(BannerManagementEvent.deleteBanner(banner.id));
                            Navigator.of(context).pop();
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
      },
    );
  }
}
