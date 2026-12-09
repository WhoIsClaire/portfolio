import 'package:flutter/material.dart';

// 自定義的滾動行為，隱藏滾動條
class NoScrollBehavior extends ScrollBehavior {
  @override
  Widget buildScrollbar(
      BuildContext context, Widget child, ScrollableDetails details) {
    return child; // 返回不顯示滾動條的 child
  }
}
