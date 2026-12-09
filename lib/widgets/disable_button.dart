import 'package:flutter/material.dart';

// 定義一個名為 DisabledButton 的 Widget
class DisabledButton extends StatelessWidget {
  final String title; // 按鈕標題
  const DisabledButton({super.key, required this.title});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 8.0,
        horizontal: 24.0,
      ), // 設定按鈕的內邊距
      child: SizedBox(
        width: double.infinity, // 設定按鈕寬度為螢幕寬度
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey[300], // 設定按鈕背景顏色為灰色
            elevation: 1, // 設定按鈕的陰影深度
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(40), // 設定圓角
            ),
          ),
          onPressed: null, // 設定為 null 使按鈕不可點擊
          child: Text(
            title, // 按鈕文字
            style: const TextStyle(
              color: Colors.black54, // 設定文字顏色為灰色
              fontWeight: FontWeight.bold, // 設定為粗體字
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}
