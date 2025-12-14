import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

class MySearchBar extends StatefulWidget {
  final bool showRotatingSuggestions;
  final bool autoFocus;
  final VoidCallback? onTap;
  final Function(String)? onSearch;
  final TextEditingController? controller;
  final List<String>? suggestions;
  final String? hintText;
  final int? categoryId;
  final String? categoryName;

  const MySearchBar({
    super.key,
    this.showRotatingSuggestions = true,
    this.autoFocus = false,
    this.onTap,
    this.onSearch,
    this.controller,
    this.suggestions,
    this.hintText,
    this.categoryId,
    this.categoryName,
  });

  @override
  State<MySearchBar> createState() => _MySearchBarState();
}

class _MySearchBarState extends State<MySearchBar>
    with SingleTickerProviderStateMixin {

  List<String> get _suggestions => widget.suggestions ?? [];

  int _currentIndex = 0;
  int _nextIndex = 1;
  Timer? _timer;
  late AnimationController _animationController;
  late Animation<Offset> _slideOutAnimation;
  late Animation<Offset> _slideInAnimation;
  late TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = widget.controller ?? TextEditingController();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _slideOutAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0, -1),
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _slideInAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    if (widget.showRotatingSuggestions) {
      _startRotation();
    }
  }

  @override
  void didUpdateWidget(MySearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.suggestions != widget.suggestions) {
      // Reset rotation khi suggestions thay đổi
      _currentIndex = 0;
      _nextIndex = 1;
    }
  }

  void _startRotation() {
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted && _suggestions.isNotEmpty) {
        _nextIndex = (_currentIndex + 1) % _suggestions.length;
        _animationController.forward(from: 0).then((_) {
          if (mounted) {
            setState(() {
              _currentIndex = _nextIndex;
            });
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animationController.dispose();
    if (widget.controller == null) {
      _textController.dispose();
    }
    super.dispose();
  }

  void _onSearchBarTap() {
    if (widget.onTap != null) {
      widget.onTap!();
    } else {
      context.pushNamed(
        'search-page',
        queryParameters: {
          if (widget.categoryId != null) 'categoryId': widget.categoryId.toString(),
          if (widget.categoryName != null) 'categoryName': widget.categoryName!,
        },
      );
    }
  }

  void _onSearchButtonTap() {
    String searchQuery = _textController.text.trim();
    
    // Nếu text rỗng và đang show rotating suggestions, dùng suggestion hiện tại
    if (widget.showRotatingSuggestions && searchQuery.isEmpty && _suggestions.isNotEmpty) {
      searchQuery = _suggestions[_currentIndex];
    }

    if (widget.onSearch != null) {
      widget.onSearch!(searchQuery);
    } else if (searchQuery.isNotEmpty) {
      context.pushNamed(
        'search-page',
        queryParameters: {
          'query': searchQuery,
          if (widget.categoryId != null) 'categoryId': widget.categoryId.toString(),
          if (widget.categoryName != null) 'categoryName': widget.categoryName!,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColor.greyBorderColor, width: 0.8),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: _onSearchBarTap,
              child: Container(
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: widget.showRotatingSuggestions
                    ? _suggestions.isEmpty
                        ? Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              widget.hintText ?? 'Tìm kiếm sản phẩm',
                              style: AppTextStyle.contentStyle.copyWith(
                                color: AppColor.greyContentColor,
                                fontSize: 14,
                              ),
                            ),
                          )
                        : ClipRect(
                            child: AnimatedBuilder(
                              animation: _animationController,
                              builder: (context, child) {
                                return Stack(
                                  children: [
                                    SlideTransition(
                                      position: _slideOutAnimation,
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          _suggestions[_currentIndex],
                                          style: AppTextStyle.contentStyle.copyWith(
                                            color: AppColor.greyContentColor,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SlideTransition(
                                      position: _slideInAnimation,
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          _suggestions[_nextIndex],
                                          style: AppTextStyle.contentStyle.copyWith(
                                            color: AppColor.greyContentColor,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          )
                    : widget.onSearch != null
                        ? Center(
                            child: TextField(
                              controller: _textController,
                              autofocus: widget.autoFocus,
                              decoration: InputDecoration(
                                isCollapsed: true,
                                hintText: widget.hintText ?? 'Tìm kiếm sản phẩm',
                                hintStyle: AppTextStyle.contentStyle.copyWith(
                                  color: AppColor.greyContentColor,
                                  fontSize: 14,
                                ),
                                border: InputBorder.none,
                              ),
                            ),
                          )
                        : Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              widget.hintText ?? 'Tìm kiếm sản phẩm',
                              style: AppTextStyle.contentStyle.copyWith(
                                color: AppColor.greyContentColor,
                                fontSize: 14,
                              ),
                            ),
                          ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: _onSearchButtonTap,
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF11E0B2),
                    Color(0xFF025BFD),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.search,
                size: 24,
                color: AppColor.whiteColor,
              ),
            ),
          )
        ],
      ),
    );
  }
}
