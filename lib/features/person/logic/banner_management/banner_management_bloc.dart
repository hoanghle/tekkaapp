import 'dart:async';
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/models/banner/banner_model.dart';
import 'package:tekka_flutter_project/models/product/product_model.dart';
import 'package:tekka_flutter_project/usecases/banner_usecase.dart';
import 'package:tekka_flutter_project/usecases/category_usecase.dart';

part 'banner_management_event.dart';
part 'banner_management_state.dart';
part 'banner_management_bloc.freezed.dart';

class BannerManagementBloc
    extends Bloc<BannerManagementEvent, BannerManagementState> {
  final BannerUsecases _bannerUsecases = BannerUsecases();
  final CategoryUsecases _categoryUsecases = CategoryUsecases();
  
  BannerManagementBloc() : super(const BannerManagementState.initial()) {
    on<_Started>(_handleStarted);
    on<_CreateBanner>(_handleCreateBanner);
    on<_UpdateBanner>(_handleUpdateBanner);
    on<_DeleteBanner>(_handleDeleteBanner);
    on<_ToggleActive>(_handleToggleActive);
    on<_ReorderBanners>(_handleReorderBanners);
    on<_SearchProducts>(_handleSearchProducts);
    on<_GetAllProducts>(_handleGetAllProducts);
  }

  FutureOr<void> _handleStarted(
    _Started event,
    Emitter<BannerManagementState> emit,
  ) async {
    try {
      emit(const BannerManagementState.loading());
      final List<BannerModel> banners = await _bannerUsecases.getAllBanners();
      emit(BannerManagementState.loaded(banners: banners));
    } catch (e) {
      print("Error at _handleStarted: $e");
      emit(const BannerManagementState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleCreateBanner(
    _CreateBanner event,
    Emitter<BannerManagementState> emit,
  ) async {
    try {
      // Lấy banners hiện tại từ state
      List<BannerModel> currentBanners = [];
      if (state is Loaded) {
        currentBanners = (state as Loaded).banners;
      } else if (state is LoadedProducts) {
        currentBanners = (state as LoadedProducts).banners;
      }
      final bool isSuccess = await _bannerUsecases.createBanner(
        title: event.title,
        imageFile: event.imageFile,
        type: event.type,
        linkValue: event.linkValue,
        displayOrder: event.displayOrder,
      );
      
      if (isSuccess) {
        final List<BannerModel> banners = await _bannerUsecases.getAllBanners();
        emit(BannerManagementState.loaded(
          banners: banners,
          message: "Tạo banner thành công!",
        ));
        // Clear message sau 1 frame
        await Future.delayed(Duration.zero);
        emit(BannerManagementState.loaded(banners: banners));
      } else {
        emit(BannerManagementState.loaded(
          banners: currentBanners,
          message: "Đã có lỗi xảy ra, vui lòng thử lại!",
        ));
        await Future.delayed(Duration.zero);
        emit(BannerManagementState.loaded(banners: currentBanners));
      }
    } catch (e) {
      print("Error at _handleCreateBanner: $e");
      emit(const BannerManagementState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleUpdateBanner(
    _UpdateBanner event,
    Emitter<BannerManagementState> emit,
  ) async {
    try {
      // Lấy banners hiện tại từ state
      List<BannerModel> currentBanners = [];
      if (state is Loaded) {
        currentBanners = (state as Loaded).banners;
      } else if (state is LoadedProducts) {
        currentBanners = (state as LoadedProducts).banners;
      }
      
      // Không emit loading để không che toàn bộ page
      final bool isSuccess = await _bannerUsecases.updateBanner(
          id: event.id,
          title: event.title,
          imageFile: event.imageFile,
          type: event.type,
          linkValue: event.linkValue,
          displayOrder: event.displayOrder,
        );
        
        if (isSuccess) {
          final List<BannerModel> banners = await _bannerUsecases.getAllBanners();
          emit(BannerManagementState.loaded(
            banners: banners,
            message: "Cập nhật banner thành công!",
          ));
          await Future.delayed(Duration.zero);
          emit(BannerManagementState.loaded(banners: banners));
        } else {
          emit(BannerManagementState.loaded(
            banners: currentBanners,
            message: "Đã có lỗi xảy ra, vui lòng thử lại!",
          ));
          await Future.delayed(Duration.zero);
          emit(BannerManagementState.loaded(banners: currentBanners));
        }
    } catch (e) {
      print("Error at _handleUpdateBanner: $e");
      emit(const BannerManagementState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleDeleteBanner(
    _DeleteBanner event,
    Emitter<BannerManagementState> emit,
  ) async {
    try {
      // Lấy banners hiện tại từ state
      List<BannerModel> currentBanners = [];
      if (state is Loaded) {
        currentBanners = (state as Loaded).banners;
      } else if (state is LoadedProducts) {
        currentBanners = (state as LoadedProducts).banners;
      }
      
      // Không emit loading để không che toàn bộ page
      final bool isSuccess = await _bannerUsecases.deleteBanner(event.id);
        
        if (isSuccess) {
          final List<BannerModel> banners = await _bannerUsecases.getAllBanners();
          emit(BannerManagementState.loaded(
            banners: banners,
            message: "Xóa banner thành công!",
          ));
          await Future.delayed(Duration.zero);
          emit(BannerManagementState.loaded(banners: banners));
        } else {
          emit(BannerManagementState.loaded(
            banners: currentBanners,
            message: "Đã có lỗi xảy ra, vui lòng thử lại!",
          ));
          await Future.delayed(Duration.zero);
          emit(BannerManagementState.loaded(banners: currentBanners));
        }
    } catch (e) {
      print("Error at _handleDeleteBanner: $e");
      emit(const BannerManagementState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleToggleActive(
    _ToggleActive event,
    Emitter<BannerManagementState> emit,
  ) async {
    try {
      // Lấy banners hiện tại từ state
      List<BannerModel> currentBanners = [];
      if (state is Loaded) {
        currentBanners = (state as Loaded).banners;
      } else if (state is LoadedProducts) {
        currentBanners = (state as LoadedProducts).banners;
      }
      
      // Không emit loading để không che toàn bộ page
      final bool isSuccess = await _bannerUsecases.toggleActive(event.id);
        
        if (isSuccess) {
          final List<BannerModel> banners = await _bannerUsecases.getAllBanners();
          emit(BannerManagementState.loaded(
            banners: banners,
            message: "Cập nhật trạng thái thành công!",
          ));
          await Future.delayed(Duration.zero);
          emit(BannerManagementState.loaded(banners: banners));
        } else {
          emit(BannerManagementState.loaded(
            banners: currentBanners,
            message: "Đã có lỗi xảy ra, vui lòng thử lại!",
          ));
          await Future.delayed(Duration.zero);
          emit(BannerManagementState.loaded(banners: currentBanners));
        }
    } catch (e) {
      print("Error at _handleToggleActive: $e");
      emit(const BannerManagementState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleReorderBanners(
    _ReorderBanners event,
    Emitter<BannerManagementState> emit,
  ) async {
    try {
      // Lấy banners hiện tại từ state
      List<BannerModel> currentBanners = [];
      if (state is Loaded) {
        currentBanners = (state as Loaded).banners;
      } else if (state is LoadedProducts) {
        currentBanners = (state as LoadedProducts).banners;
      }
      
      // Không emit loading để không che toàn bộ page
      final bool isSuccess = await _bannerUsecases.reorderBanners(event.bannerOrders);
        
        if (isSuccess) {
          final List<BannerModel> banners = await _bannerUsecases.getAllBanners();
          emit(BannerManagementState.loaded(
            banners: banners,
            message: "Sắp xếp banner thành công!",
          ));
          await Future.delayed(Duration.zero);
          emit(BannerManagementState.loaded(banners: banners));
        } else {
          emit(BannerManagementState.loaded(
            banners: currentBanners,
            message: "Đã có lỗi xảy ra, vui lòng thử lại!",
          ));
          await Future.delayed(Duration.zero);
          emit(BannerManagementState.loaded(banners: currentBanners));
        }
    } catch (e) {
      print("Error at _handleReorderBanners: $e");
      emit(const BannerManagementState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleSearchProducts(
    _SearchProducts event,
    Emitter<BannerManagementState> emit,
  ) async {
    try {
      List<BannerModel> currentBanners = [];
      if (state is Loaded) {
        currentBanners = (state as Loaded).banners;
      } else if (state is LoadedProducts) {
        currentBanners = (state as LoadedProducts).banners;
      }

      final List<Product> products = await _categoryUsecases.searchProducts(
        query: event.query,
        categoryId: 0,
      );
      
      emit(BannerManagementState.loadedProducts(
        banners: currentBanners,
        products: products,
      ));
    } catch (e) {
      print("Error at _handleSearchProducts: $e");
      emit(const BannerManagementState.error(
          "Đã có lỗi xảy ra khi tìm kiếm sản phẩm!"));
    }
  }

  FutureOr<void> _handleGetAllProducts(
    _GetAllProducts event,
    Emitter<BannerManagementState> emit,
  ) async {
    try {
      List<BannerModel> currentBanners = [];
      if (state is Loaded) {
        currentBanners = (state as Loaded).banners;
      } else if (state is LoadedProducts) {
        currentBanners = (state as LoadedProducts).banners;
      }

      final List<Product> products = await _categoryUsecases.getAllProducts();
      
      emit(BannerManagementState.loadedProducts(
        banners: currentBanners,
        products: products,
      ));
    } catch (e) {
      print("Error at _handleGetAllProducts: $e");
      emit(const BannerManagementState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }
}
