import 'package:flutter/material.dart';

class ButtonStyle02 extends StatelessWidget {
  final String title; // 按鈕標題
  final VoidCallback onPressed; // 按鈕點擊事件

  const ButtonStyle02({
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
            foregroundColor: Colors.white,
            elevation: 6, // 取消按鈕的陰影效果
            padding: const EdgeInsets.symmetric(
                vertical: 12.0, horizontal: 4.0), // 設定按鈕的內部邊距
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(40), // 設定圓角
            ),
          ),
          onPressed: onPressed, // 按鈕的事件處理
          child: Container(
            padding: const EdgeInsets.all(8.0), 
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.blue[300]!,
                  const Color.fromARGB(255, 2, 81, 151)
                ], // 漸層顏色
                begin: Alignment.centerLeft, // 漸層開始位置
                end: Alignment.centerRight, // 漸層結束位置
              ),
              borderRadius: BorderRadius.circular(40), // 設定圓角
            ),
            child: Center(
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
        ),
      ),
    );
  }
}
