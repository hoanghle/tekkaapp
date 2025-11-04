import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/models/category/category_model.dart';
import 'package:tekka_flutter_project/widgets/category/category_tree.dart';
import 'package:tekka_flutter_project/widgets/my_icon_button.dart';

class CategoryNode extends StatefulWidget {
  final Category category;
  final Map<int?, List<Category>> categoryMap;
  final double indent;
  final Function(int)? onEditTap;
  final Function(int)? onDeleteTap;

  const CategoryNode({
    super.key,
    required this.category,
    required this.categoryMap,
    required this.indent,
    this.onEditTap,
    this.onDeleteTap,
  });

  @override
  State<CategoryNode> createState() => _CategoryNodeState();
}

class _CategoryNodeState extends State<CategoryNode> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final hasChildren =
        (widget.categoryMap[widget.category.id]?.isNotEmpty ?? false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            if (hasChildren) {
              setState(() => isExpanded = !isExpanded);
            }
          },
          child: Padding(
            padding: EdgeInsets.only(left: widget.indent, top: 8, bottom: 8),
            child: Row(
              children: [
                if (hasChildren)
                  Row(
                    children: [
                      Image.asset(
                        isExpanded ? AppString.arrowUp : AppString.arrowDown,
                        width: 24,
                        height: 24,
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                Expanded(
                  child: Text(
                    widget.category.name,
                    style: TextStyle(
                      fontFamily: AppTextStyle.montFont,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: widget.category.isActive == 1
                          ? AppColor.blackColor
                          : AppColor.disableColor,
                    ),
                  ),
                ),
                MyIconButton(
                  iconUrl: AppString.pencilIcon,
                  onTap: () {
                    if (widget.onEditTap != null) {
                      widget.onEditTap!(widget.category.id);
                    }
                  },
                ),
                const SizedBox(width: 8),
                MyIconButton(
                  iconUrl: AppString.alertIcon,
                  onTap: () {
                    if (widget.onDeleteTap != null) {
                      widget.onDeleteTap!(widget.category.id);
                    }
                  },
                ),
              ],
            ),
          ),
        ),
        if (isExpanded)
          CategoryTree(
            categoryMap: widget.categoryMap,
            parentId: widget.category.id,
            indent: widget.indent + 32,
            onEditTap: widget.onEditTap,
            onDeleteTap: widget.onDeleteTap,
          ),
        const SizedBox(height: 16)
      ],
    );
  }
}
