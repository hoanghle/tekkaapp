import 'package:flutter/widgets.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

class MyTabItem extends StatefulWidget {
  final String text;
  final bool isChosen;
  final VoidCallback? onTap;
  final int itemCount;
  const MyTabItem({
    super.key,
    required this.text,
    this.isChosen = false,
    this.onTap,
    this.itemCount = 0,
  });

  @override
  State<MyTabItem> createState() => _MyTabItemState();
}

class _MyTabItemState extends State<MyTabItem> {
  @override
  Widget build(BuildContext context) {
    final double tabWidth = MediaQuery.of(context).size.width / widget.itemCount;
    return GestureDetector(
      onTap: widget.onTap ?? () {},
      child: SizedBox(
        width: tabWidth,
        child: Padding(
          padding: const EdgeInsets.only(right: 16.0),
          child: Column(
            children: [
              Text(
                widget.text,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: widget.isChosen ? FontWeight.bold : FontWeight.w500,
                  color: widget.isChosen ? AppColor.primaryColor : AppColor.blackColor,
                  fontFamily: AppTextStyle.montFont,
                ),
              ),
              const SizedBox(height: 6),
              Visibility(
                visible: widget.isChosen,
                child: Container(
                  height: 2,
                  color: AppColor.primaryColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
