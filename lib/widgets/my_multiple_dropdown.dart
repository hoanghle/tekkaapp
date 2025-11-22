import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/models/product/product_model.dart';

class MyMultipleProductDropList extends StatefulWidget {
  final String? title;
  final String? hint;
  final List<Product> listData;
  final List<Product> selectedItems;
  final Function(List<Product>) onChangeSelectedItem;

  const MyMultipleProductDropList({
    this.title,
    this.hint,
    required this.listData,
    this.selectedItems = const [],
    required this.onChangeSelectedItem,
    super.key,
  });

  @override
  State<MyMultipleProductDropList> createState() =>
      _MyMultipleProductDropListState();
}

class _MyMultipleProductDropListState extends State<MyMultipleProductDropList> {
  late List<Product> _selectedItems;
  bool _isSelecting = false;

  @override
  void initState() {
    super.initState();
    _selectedItems = [...widget.selectedItems];
  }

  // ✅ CRITICAL: Sync state khi widget.selectedItems thay đổi từ bên ngoài
  @override
  void didUpdateWidget(MyMultipleProductDropList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedItems != oldWidget.selectedItems) {
      _selectedItems = [...widget.selectedItems];
    }
  }

  Widget _checkBox(bool isCheck) {
    return Container(
      height: 20,
      width: 20,
      decoration: BoxDecoration(
        border: Border.all(color: isCheck ? Colors.transparent : Colors.grey),
        borderRadius: BorderRadius.circular(4),
        color: isCheck ? Colors.blue : Colors.transparent,
      ),
      child: isCheck
          ? const Icon(Icons.check, size: 16, color: Colors.white)
          : null,
    );
  }

  Widget _item(Product item, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            _selectedItems.removeWhere((e) => e.id == item.id);
            widget.onChangeSelectedItem(_selectedItems);
          } else {
            if (_selectedItems.length >= 3) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text("Bạn chỉ được chọn tối đa 3 danh mục")));
              return;
            }
            _selectedItems.add(item);
            widget.onChangeSelectedItem(_selectedItems);
          }
        });
      },
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        margin: const EdgeInsets.only(bottom: 16),
        color: isSelected ? const Color(0xffE7F4FF) : Colors.transparent,
        child: Row(
          children: [
            _checkBox(isSelected),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                item.name,
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _selectedChip(Product item) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      height: 30,
      decoration: BoxDecoration(
        color: Colors.blue,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ✅ FIX: Thay Flexible bằng ConstrainedBox với maxWidth cụ thể
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 150),
            child: Text(
              item.name,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white),
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: () {
              setState(() {
                _selectedItems.removeWhere((e) => e.id == item.id);
                widget.onChangeSelectedItem(_selectedItems);
              });
            },
            child: const Icon(Icons.close, color: Colors.white, size: 16),
          ),
        ],
      ),
    );
  }

  Widget _closingField() {
    return GestureDetector(
      onTap: () => setState(() => _isSelecting = true),
      child: Container(
        height: 55,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: AppBoxDecoration.cardBorderRadius,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _selectedItems.isEmpty
                  ? (widget.hint ?? '')
                  : "${_selectedItems.length} đã chọn",
              style: AppTextStyle.contentStyle,
            ),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }

  Widget _openingField() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade400),
        borderRadius: AppBoxDecoration.cardBorderRadius,
      ),
      child: Column(
        children: [
          // Header
          GestureDetector(
            onTap: () => setState(() => _isSelecting = false),
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // ✅ FIX: Wrap SingleChildScrollView trong Expanded thay vì Flexible
                  Expanded(
                    child: _selectedItems.isEmpty
                        ? Text(widget.hint ?? '',
                            style: AppTextStyle.contentStyle)
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children:
                                  _selectedItems.map(_selectedChip).toList(),
                            ),
                          ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_drop_up),
                ],
              ),
            ),
          ),

          // List
          ClipRRect(
            borderRadius: AppBoxDecoration.cardBorderRadius,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 250),
              child: SingleChildScrollView(
                child: Column(
                  children: widget.listData.map((item) {
                    bool isSelected =
                        _selectedItems.any((e) => e.id == item.id);
                    return _item(item, isSelected);
                  }).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.title != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 6, left: 4),
            child: Text(
              widget.title!,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        _isSelecting ? _openingField() : _closingField(),
      ],
    );
  }
}
