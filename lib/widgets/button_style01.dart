import 'package:flutter/material.dart';

// 定義一個單獨的 ButtonStyle01 Widget
class ButtonStyle01 extends StatelessWidget {
  final String title; // 按鈕標題
  final VoidCallback onPressed; // 按鈕點擊事件

  const ButtonStyle01({
    super.key,
    required this.title,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical:8.0,horizontal:24.0), // 設定按鈕的內邊距
      child: SizedBox(
        width: double.infinity, // 設定按鈕寬度為螢幕寬度
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue[300], // 設定按鈕背景顏色為藍色
            elevation: 1, // 設定按鈕的陰影深度
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(40), // 設定圓角
            ),
            // padding: const EdgeInsets.symmetric(vertical: 16.0), // 設定按鈕的內部邊距
          ),
          onPressed: onPressed, // 按鈕的事件處理
          child: Text(
            title, // 按鈕文字
            style: const TextStyle(
              color: Colors.white, // 設定文字顏色為白色
              fontWeight: FontWeight.bold, // 設定為粗體字
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}
