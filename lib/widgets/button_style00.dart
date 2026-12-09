import 'package:flutter/material.dart';
class ButtonStyle00 extends StatelessWidget {
  final String title; // 按鈕標題
  final VoidCallback onPressed; // 按鈕點擊事件
  const ButtonStyle00({
    super.key,
    required this.title,
    required this.onPressed,
  });
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 24.0), // 設定按鈕的內邊距
      child: SizedBox(
        width: double.infinity, // 設定按鈕寬度為螢幕寬度
        height: 60, // 設定按鈕的高度
        child: Stack(
          alignment: Alignment.center, // 將文字置中
          children: [
            // 使用圖片作為背景
            ClipRRect(
              borderRadius: BorderRadius.circular(40), // 設定圓角
              child: Image.asset(
                'assets/01_APP_首頁/big_btn.png',
                fit: BoxFit.contain, // 使圖片覆蓋整個按鈕
                width: double.infinity,
                height: double.infinity, // 確保圖片填滿整個按鈕
              ),
            ),
            // 按鈕文字
            Text(
              title, // 按鈕文字
              style: const TextStyle(
                color: Colors.white, // 設定文字顏色為白色
                fontWeight: FontWeight.bold, // 設定為粗體字
                fontSize: 16,
              ),
            ),
            // 點擊事件
            Positioned.fill(
              child: Material(
                color: Colors.transparent, // 讓背景透明以便點擊事件
                child: InkWell(
                  borderRadius: BorderRadius.circular(40), // 設定圓角
                  onTap: onPressed, // 按鈕的事件處理
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}