import 'package:flutter/widgets.dart';
import 'package:tekka_flutter_project/models/category/category_model.dart';
import 'package:tekka_flutter_project/widgets/category/category_node.dart';

class CategoryTree extends StatelessWidget {
  final Map<int?, List<Category>> categoryMap;
  final int? parentId;
  final double indent;
  final Function(int)? onEditTap;
  final Function(int)? onDeleteTap;

  const CategoryTree({
    super.key,
    required this.categoryMap,
    this.parentId,
    this.indent = 0,
    this.onEditTap,
    this.onDeleteTap,
  });

  @override
  Widget build(BuildContext context) {
    final children = categoryMap[parentId] ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children.map((cat) {
        return CategoryNode(
          category: cat,
          categoryMap: categoryMap,
          indent: indent,
          onEditTap: onEditTap,
          onDeleteTap: onDeleteTap,
        );
      }).toList(),
    );
  }
}

