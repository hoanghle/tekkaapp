import 'package:flutter/material.dart';

class AppColor {
  static const primaryColor = Color(0xff0082FC);
  static const secondaryColor = Color(0xffC8E4FD);
  static const tealColor = Color(0xff11E0B2);
  static const lightBlueColor = Color(0xff0CD6FD);
  static const darkBlueColor = Color(0xff025BFD);
  static const greyBorderColor = Color(0xffD9D9D9);
  static const greyIconColor = Color(0xff8F8F93);
  static const greyD9Color = Color(0xffD9D9D9);
  static const greyContentColor = Colors.grey;
  static const lightGreyColor = Color(0xffF2F2F7);  
  static const disableColor = Color(0xffC8C8CB);
  static const alertColor = Color(0xffDC0E0E);
  static const orangeColor = Color(0xffFD7B06);
  static const starColor = Color(0xffFFB800);
  static const blackColor = Colors.black;
  static const whiteColor = Colors.white;
  static const backgroundColor = Color(0xffF5F5F5);
}

class AppPadding {
  static const pageHorizontalPadding = EdgeInsets.symmetric(horizontal: 16.0);
}

class AppTextStyle {
  static const montFont = "Montserrat";
  static const lableStyle = TextStyle(
    fontSize: AppValue.defaultFontSize,
    color: Colors.black,
    fontWeight: FontWeight.w600,
    fontFamily: montFont,
  );
  static const contentStyle = TextStyle(
    fontSize: AppValue.defaultFontSize,
    color: Colors.black,
    fontWeight: FontWeight.w500,
    fontFamily: montFont,
  );
  static const montStyle = TextStyle(
    fontFamily: montFont,
    fontSize: AppValue.defaultFontSize,
  );
  static const headerStyle = TextStyle(
    fontFamily: montFont,
    fontSize: AppValue.headerSize,
    color: AppColor.blackColor,
    fontWeight: FontWeight.bold,
  );
  static const titleStyle = TextStyle(
    fontFamily: montFont,
    fontSize: AppValue.titleFontSize,
    color: AppColor.blackColor,
    fontWeight: FontWeight.bold,
  );
  static const subTitleStyle = TextStyle(
    fontFamily: montFont,
    fontSize: AppValue.defaultFontSize,
    color: AppColor.blackColor,
    fontWeight: FontWeight.w600,
  );
}

class AppBoxDecoration {
  static const textFieldBorderRadius = BorderRadius.all(Radius.circular(100.0));
  static const buttonBorderRadius = BorderRadius.all(Radius.circular(8.0));
  static const cardBorderRadius = BorderRadius.all(Radius.circular(8.0));
}

class AppValue {
  static const headerSize = 24.0;
  static const defaultSpacing = 16.0;
  static const titleFontSize = 16.0;
  static const defaultFontSize = 14.0;
  static const smallFontSize = 12.0;
  static const smallestFontSize = 10.0;
}
