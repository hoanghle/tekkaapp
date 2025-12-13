import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:intl/intl.dart';
import 'package:tekka_flutter_project/core/constants/numbers.dart';
import 'package:tekka_flutter_project/models/product/product_model.dart';
import 'package:tekka_flutter_project/models/voucher/voucher.dart';
import 'package:tekka_flutter_project/usecases/category_usecase.dart';
import 'package:tekka_flutter_project/usecases/voucher_usecase.dart';

part 'admin_voucher_event.dart';
part 'admin_voucher_state.dart';
part 'admin_voucher_bloc.freezed.dart';

class AdminVoucherBloc extends Bloc<AdminVoucherEvent, AdminVoucherState> {
  final VoucherUsecase _voucherUsecase = VoucherUsecase();
  final CategoryUsecases _categoryUsecase = CategoryUsecases();
  int _currentPage = 1;

  AdminVoucherBloc() : super(const AdminVoucherState.initial()) {
    on<_Started>(_handleStarted);
    on<_GetVouchers>(_handleGetVouchers);
    on<_CreateVoucher>(_handleCreateVoucher);
    on<_ChooseTypeVoucher>(_handleChooseTypeVoucher);
    on<_ChooseScopeVoucher>(_handleChooseScopeVoucher);
    on<_ChooseTypeReceive>(_handleChooseTypeReceive);
    on<_GetAllProducts>(_handleGetAllProducts);
    on<_ChooseProduct>(_handleChooseProduct);
    on<_ClearAllInformations>(_handleClearAllInformations);
    on<_LoadMoreProduct>(_handleLoadMoreProduct);
    on<_SearchProducts>(_handleSearchProducts);
    on<_UpdateVoucher>(_handleUpdateVoucher);
    on<_SetInitialInformations>(_handleSetInitialInformations);
    on<_SetInitialProductIds>(_handleSetInitialProductIds);
    on<_DeleteVoucher>(_handleDeleteVoucher);
    on<_ChangeTab>(_handleChangeTab);
    on<_GetAvailableVouchers>(_handleGetAvailableVouchers);
    on<_GetDisabledVouchers>(_handleGetDisabledVouchers);
    on<_UpdateStatusVoucher>(_handleUpdateVoucherStatus);
  }

  FutureOr<void> _handleStarted(
    _Started event,
    Emitter<AdminVoucherState> emit,
  ) async {
    try {
      emit(const AdminVoucherState.loading());
      final List<Voucher> availableVouchers =
          await _voucherUsecase.getAvailableVouchers();
      final List<Voucher> disabledVouchers =
          await _voucherUsecase.getDisabledVouchers();
      emit(AdminVoucherState.loaded(
        availableVouchers: availableVouchers,
        disabledVouchers: disabledVouchers,
      ));
    } catch (e) {
      print("Error at _handleStarted: $e");
      emit(const AdminVoucherState.error("Đã có lỗi xảy ra khi tải voucher"));
    }
  }

  FutureOr<void> _handleGetVouchers(
    AdminVoucherEvent event,
    Emitter<AdminVoucherState> emit,
  ) async {
    try {
      emit(const AdminVoucherState.loading());
      final List<Voucher> vouchers = await _voucherUsecase.getAllVouchers();
      emit(AdminVoucherState.loaded(vouchers: vouchers));
    } catch (e) {
      print("Error at _handleGetVouchers: $e");
      emit(const AdminVoucherState.error("Đã có lỗi xảy ra khi tải voucher"));
    }
  }

  FutureOr<void> _handleCreateVoucher(
    _CreateVoucher event,
    Emitter<AdminVoucherState> emit,
  ) async {
    String? nameError;
    String? codeError;
    String? valueError;
    String? amountError;
    String? amountPerPersionError;
    String? timeStartError;
    String? timeEndError;
    String? descriptionError;
    String? minOrderValueError;
    String? maxOrderValueError;

    DateTime? start;
    DateTime? end;

    try {
      final inputFormat = DateFormat('dd/MM/yyyy HH:mm');
      start = inputFormat.parse(event.timeStart);
      end = inputFormat.parse(event.timeEnd);
    } catch (_) {
      timeStartError = "Định dạng thời gian không hợp lệ";
    }

    if (event.name.isEmpty) {
      nameError = "Vui lòng nhập tên voucher";
    }
    if (event.code.isEmpty) {
      codeError = "Vui lòng không bỏ trống";
    }
    if (event.value.isEmpty) {
      valueError = "Vui lòng không bỏ trống";
    }
    if (event.totalQuantity.isEmpty) {
      amountError = "Vui lòng không bỏ trống";
    }
    if (event.userLimtValue.isEmpty) {
      amountPerPersionError = "Vui lòng không bỏ trống";
    }
    // if (event.timeStart.isEmpty) {
    //   timeStartError = "Vui lòng không bỏ trống";
    // } else if (event.timeStart.compareTo(event.timeEnd) > 0) {
    //   timeStartError = "Thời gian bắt đầu phải nhỏ hơn thời gian kết thúc";
    // }
    // if (event.timeEnd.isEmpty) {
    //   timeEndError = "Vui lòng không bỏ trống";
    // } else if (event.timeEnd.compareTo(DateTime.now().toString()) < 0) {
    //   timeEndError = "Không thể kết thúc trong quá khứ";
    // }
    if (event.timeStart.isEmpty) {
      timeStartError = "Vui lòng không bỏ trống";
    } else if (start == null) {
      print("start is null");
      timeStartError = "Thời gian bắt đầu không hợp lệ";
    }

    if (event.timeEnd.isEmpty) {
      print("end is null");
      timeEndError = "Vui lòng không bỏ trống";
    } else if (end == null) {
      timeEndError = "Thời gian kết thúc không hợp lệ";
    }

    if (start != null && end != null) {
      if (start.isAfter(end)) {
        timeStartError = "Thời gian bắt đầu phải nhỏ hơn thời gian kết thúc";
      }

      if (end.isBefore(DateTime.now())) {
        timeEndError = "Không thể kết thúc trong quá khứ";
      }
    }

    if (event.description.isEmpty) {
      descriptionError = "Vui lòng không bỏ trống";
    }

    if (event.minOrderValue.isNotEmpty && event.type == 0) {
      try {
        final int minOrderValue = int.parse(event.minOrderValue);
        final int value = int.parse(event.value);
        if (minOrderValue > value) {
          minOrderValueError = "Giá trị không hợp lệ";
        }
      } catch (e) {
        minOrderValueError = "Giá trị không hợp lệ";
      }
    }

    if (event.maxDiscountValue != null) {
      try {
        final int maxOrderValue = int.parse(event.maxDiscountValue!);
        final int value = int.parse(event.value);
        if (maxOrderValue > value) {
          maxOrderValueError = "Giá trị không hợp lệ";
        }
      } catch (e) {
        maxOrderValueError = "Giá trị không hợp lệ";
      }
    }

    bool isValid = nameError == null &&
        codeError == null &&
        valueError == null &&
        amountError == null &&
        amountPerPersionError == null &&
        timeStartError == null &&
        timeEndError == null &&
        descriptionError == null &&
        minOrderValueError == null &&
        maxOrderValueError == null;

    if (!isValid) {
      emit(AdminVoucherState.loaded(
        vouchers: state.vouchers,
        nameError: nameError,
        codeError: codeError,
        valueError: valueError,
        amountError: amountError,
        amountPerPersionError: amountPerPersionError,
        timeStartError: timeStartError,
        timeEndError: timeEndError,
        descriptionError: descriptionError,
        minOrderValueError: minOrderValueError,
        maxDiscountValueError: maxOrderValueError,
      ));
      return;
    } else {
      try {
        if (state is Loaded) {
          final loadedState = state as Loaded;
          emit(const AdminVoucherState.loading());

          final inputFormat = DateFormat('dd/MM/yyyy HH:mm');
          final timeStart = inputFormat.parse(event.timeStart);
          final timeEnd = inputFormat.parse(event.timeEnd);

          final Voucher? newVoucher = await _voucherUsecase.createVoucher(
            code: event.code,
            name: event.name,
            value: int.parse(event.value),
            description: event.description,
            timeStart: timeStart,
            timeEnd: timeEnd,
            type: event.type == 0 ? "fixed" : "percent",
            minOrderValue: int.parse(event.minOrderValue),
            maxDiscountValue:
                event.maxDiscountValue != "" && event.maxDiscountValue != null
                    ? int.parse(event.maxDiscountValue!)
                    : null,
            totalQuantity: int.parse(event.totalQuantity),
            userLimtValue: int.parse(event.userLimtValue),
            applyScope: event.applyScope == 0 ? "all" : "specific",
            isActive: event.isActive,
            isRequired: event.isRequired,
            productIds: event.productIds,
          );
          if (newVoucher != null) {
            final updatedVouchers = List<Voucher>.from(loadedState.vouchers)
              ..add(newVoucher);
            emit(const AdminVoucherState.loaded(
              message: "Tạo voucher thành công",
            ));
            emit(Loaded(
              vouchers: updatedVouchers,
              message: null,
            ));
          } else {
            emit(loadedState.copyWith(
                message: "Đã có lỗi xảy ra trong quá trình tạo voucher"));
            emit(loadedState.copyWith(message: null));
          }
        }
      } catch (e) {
        print("Error at _handleCreateVoucher: $e");
        emit(const AdminVoucherState.error("Đã có lỗi xảy ra khi tạo voucher"));
      }
    }
  }

  FutureOr<void> _handleChooseTypeVoucher(
    _ChooseTypeVoucher event,
    Emitter<AdminVoucherState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(loadedState.copyWith(selectedTypeValue: event.value));
      }
    } catch (e) {
      print("Error at _handleChooseTypeVoucher: $e");
      emit(const AdminVoucherState.error(
          "Đã có lỗi xảy ra khi chọn loại voucher"));
    }
  }

  FutureOr<void> _handleChooseScopeVoucher(
    _ChooseScopeVoucher event,
    Emitter<AdminVoucherState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(loadedState.copyWith(selectedScopeValue: event.value));
      }
    } catch (e) {
      print("Error at _handleChooseScopeVoucher: $e");
      emit(const AdminVoucherState.error(
          "Đã có lỗi xảy ra khi chọn phạm vi áp dụng voucher"));
    }
  }

  FutureOr<void> _handleChooseTypeReceive(
    _ChooseTypeReceive event,
    Emitter<AdminVoucherState> emit,
  ) async {
    if (state is Loaded) {
      final loadedState = state as Loaded;
      emit(loadedState.copyWith(selectedTypeReceive: event.value));
    }
  }

  FutureOr<void> _handleGetAllProducts(
    _GetAllProducts event,
    Emitter<AdminVoucherState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(const AdminVoucherState.loading());
        final List<Product> products =
            await _categoryUsecase.getAllProductsPagination();
        emit(loadedState.copyWith(products: products));
      }
    } catch (e) {
      print("Error at _handleGetAllProducts: $e");
      emit(const AdminVoucherState.error(
          "Đã có lỗi xảy ra khi tải danh sách sản phẩm"));
    }
  }

  FutureOr<void> _handleChooseProduct(
    _ChooseProduct event,
    Emitter<AdminVoucherState> emit,
  ) async {
    if (state is Loaded) {
      final loadedState = state as Loaded;
      if (event.isSelected == true) {
        emit(loadedState.copyWith(
            productIds: [...loadedState.productIds, event.productId]));
      } else {
        if (loadedState.productIds.contains(event.productId)) {
          emit(loadedState.copyWith(
              productIds: [...loadedState.productIds]
                ..remove(event.productId)));
        }
      }
    }
  }

  FutureOr<void> _handleClearAllInformations(
    _ClearAllInformations event,
    Emitter<AdminVoucherState> emit,
  ) async {
    if (state is Loaded) {
      final loadedState = state as Loaded;
      emit(loadedState.copyWith(
        productIds: [],
        nameError: null,
        codeError: null,
        descriptionError: null,
        minOrderValueError: null,
        valueError: null,
        timeStartError: null,
        timeEndError: null,
        amountError: null,
        amountPerPersionError: null,
      ));
    }
  }

  FutureOr<void> _handleLoadMoreProduct(
    _LoadMoreProduct event,
    Emitter<AdminVoucherState> emit,
  ) async {
    try {
      if (state is! Loaded) return;
      final loadedState = state as Loaded;
      if (loadedState.hasReachedEnd || loadedState.isLoadingMore) return;
      emit(loadedState.copyWith(isLoadingMore: true));

      try {
        _currentPage += 1;
        final List<Product> newProducts =
            await _categoryUsecase.getAllProductsPagination(
          page: _currentPage,
        );
        final hasReachEnd = newProducts.length < AppNumber.limitLoad;
        emit(
          loadedState.copyWith(
            products: [...loadedState.products, ...newProducts],
            isLoadingMore: false,
            hasReachedEnd: hasReachEnd,
          ),
        );
      } catch (e) {
        print("Error at _handleLoadMoreProduct: $e");
        emit(loadedState.copyWith(isLoadingMore: false));
      }
    } catch (e) {
      print("Error at _handleLoadMoreProduct: $e");
    }
  }

  FutureOr<void> _handleSearchProducts(
    _SearchProducts event,
    Emitter<AdminVoucherState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(const AdminVoucherState.loading());
        _currentPage = 1;
        final List<Product> products =
            await _categoryUsecase.getAllProductsPagination(
          search: event.search,
          page: _currentPage,
        );
        emit(loadedState.copyWith(products: products));
      }
    } catch (e) {
      print("Error at _handleSearchProducts: $e");
      emit(const AdminVoucherState.error(
          "Đã có lỗi xảy ra khi tải danh sách sản phẩm"));
    }
  }

  FutureOr<void> _handleUpdateVoucher(
    _UpdateVoucher event,
    Emitter<AdminVoucherState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(const AdminVoucherState.loading());
        final inputFormat = DateFormat('dd/MM/yyyy HH:mm');
        final timeStart = inputFormat.parse(event.timeStart);
        final timeEnd = inputFormat.parse(event.timeEnd);
        String? timeStartError;
        String? timeEndError;
        if (timeStart.isAfter(timeEnd)) {
          timeStartError = "Thời gian bắt đầu phải nhỏ hơn thời gian kết thúc";
        }
        if (timeEnd.isBefore(DateTime.now())) {
          timeEndError = "Không thể kết thúc trong quá khứ";
        }

        final bool isValid = timeStartError == null && timeEndError == null;

        if (!isValid) {
          emit(loadedState.copyWith(
            timeStartError: timeStartError,
            timeEndError: timeEndError,
          ));
          return;
        }

        final Voucher? voucher = await _voucherUsecase.updateVoucher(
          id: event.id,
          code: event.code,
          name: event.name,
          value: int.parse(event.value),
          description: event.description,
          timeStart: timeStart,
          timeEnd: timeEnd,
          type: event.type == 0 ? "fixed" : "percent",
          minOrderValue: int.parse(event.minOrderValue),
          maxDiscountValue:
              event.maxDiscountValue != "" && event.maxDiscountValue != null
                  ? int.parse(event.maxDiscountValue!)
                  : null,
          totalQuantity: int.parse(event.totalQuantity),
          userLimtValue: int.parse(event.userLimtValue),
          applyScope: event.applyScope == 0 ? "all" : "specific",
          isActive: event.isActive,
          isRequired: event.isRequired,
          productIds: event.productIds,
        );

        if (voucher != null) {
          final List<Voucher> updatedVoucher = [...loadedState.availableVouchers];
          updatedVoucher.removeWhere((element) => element.id == voucher.id);
          updatedVoucher.add(voucher);
          emit(loadedState.copyWith(availableVouchers: updatedVoucher));
        } else {
          emit(loadedState.copyWith(message: "Cập nhật voucher thất bại"));
          emit(loadedState.copyWith(message: null));
        }
      }
    } catch (e) {
      print("Error at _handleUpdateVoucher: $e");
      emit(const AdminVoucherState.error(
          "Đã có lỗi xảy ra khi cập nhật voucher"));
    }
  }

  FutureOr<void> _handleSetInitialInformations(
    _SetInitialInformations event,
    Emitter<AdminVoucherState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(
          loadedState.copyWith(
            productIds:
                event.voucher.appliedProducts.map((e) => e.productId).toList(),
            selectedScopeValue: event.voucher.applyScope == 'all' ? 0 : 1,
            selectedTypeReceive: event.voucher.isRequired,
            selectedTypeValue: event.voucher.type == 'fixed' ? 0 : 1,
          ),
        );
      }
    } catch (e) {
      print("Error at _handleSetInitialInformations: $e");
    }
  }

  FutureOr<void> _handleSetInitialProductIds(
    _SetInitialProductIds event,
    Emitter<AdminVoucherState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(loadedState.copyWith(productIds: event.productIds));
      }
    } catch (e) {
      print("Error at _handleSetInitialProductIds: $e");
    }
  }

  FutureOr<void> _handleDeleteVoucher(
    _DeleteVoucher event,
    Emitter<AdminVoucherState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(const AdminVoucherState.loading());
        final deletedProductId = await _voucherUsecase.deleteVoucher(event.id);
        if (deletedProductId != 0) {
          final List<Voucher> updatedVoucher = [...loadedState.vouchers];
          updatedVoucher.removeWhere((element) => element.id == event.id);
          emit(loadedState.copyWith(vouchers: updatedVoucher));
        }
      }
    } catch (e) {
      print("Error at _handleDeleteVoucher: $e");
      emit(const AdminVoucherState.error("Đã có lỗi xảy ra khi xóa voucher"));
    }
  }

  FutureOr<void> _handleChangeTab(
    _ChangeTab event,
    Emitter<AdminVoucherState> emit,
  ) async {
    if (state is Loaded) {
      final loadedState = state as Loaded;
      emit(loadedState.copyWith(selectedIndex: event.index));
    }
  }

  FutureOr<void> _handleGetAvailableVouchers(
    _GetAvailableVouchers event,
    Emitter<AdminVoucherState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(const AdminVoucherState.loading());
        final List<Voucher> vouchers =
            await _voucherUsecase.getAvailableVouchers();
        emit(loadedState.copyWith(availableVouchers: vouchers));
      }
    } catch (e) {
      print("Error at _handleGetAvailableVouchers: $e");
      emit(const AdminVoucherState.error("Đã có lỗi xảy ra"));
    }
  }

  FutureOr<void> _handleGetDisabledVouchers(
    _GetDisabledVouchers event,
    Emitter<AdminVoucherState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(const AdminVoucherState.loading());
        final List<Voucher> vouchers =
            await _voucherUsecase.getDisabledVouchers();
        emit(loadedState.copyWith(disabledVouchers: vouchers));
      }
    } catch (e) {
      print("Error at _handleGetDisabledVouchers: $e");
      emit(const AdminVoucherState.error("Đã có lỗi xảy ra"));
    }
  }

  FutureOr<void> _handleUpdateVoucherStatus(
    event,
    Emitter<AdminVoucherState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(const AdminVoucherState.loading());
        final Voucher? updatedVoucher =
            await _voucherUsecase.updateVoucherStatus(event.id, event.isActive);
        if (updatedVoucher != null) {
          final List<Voucher> updatedVouchers = [
            ...loadedState.availableVouchers
          ];
          final index = updatedVouchers.indexWhere((v) => v.id == event.id);
          if (index != -1) {
            updatedVouchers[index] = updatedVoucher;
          }
          emit(loadedState.copyWith(availableVouchers: updatedVouchers));
        } else {
          emit(loadedState.copyWith(
              message: "Cập nhật thất bại, vui lòng thử lại"));
        }
      }
    } catch (e) {
      print("Error at _handleUpdateVoucherStatus: $e");
      emit(const AdminVoucherState.error("Đã có lỗi xảy ra"));
    }
  }
}
