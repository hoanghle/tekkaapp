import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tekka_flutter_project/features/main/home/bloc/search_bloc.dart';
import 'package:tekka_flutter_project/features/main/home/presentation/widgets/product_grid_with_filters.dart';
import 'package:tekka_flutter_project/models/product/product_model.dart';

class SearchResultsGrid extends StatefulWidget {
  final List<Product> products;
  final bool hasMore;
  final bool isLoadingMore;

  const SearchResultsGrid({
    super.key,
    required this.products,
    this.hasMore = false,
    this.isLoadingMore = false,
  });

  @override
  State<SearchResultsGrid> createState() => _SearchResultsGridState();
}

class _SearchResultsGridState extends State<SearchResultsGrid> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<SearchBloc>().add(const SearchEvent.loadMoreSearchResults());
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ProductGridWithFilters(
      products: widget.products,
      hasMore: widget.hasMore,
      isLoadingMore: widget.isLoadingMore,
      scrollController: _scrollController,
    );
  }
}
