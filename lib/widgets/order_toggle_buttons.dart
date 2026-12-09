import 'package:flutter/material.dart';

class OrderToggleButtonsWidget extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onPressed;

  const OrderToggleButtonsWidget({
    super.key,
    required this.selectedIndex,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    return ToggleButtons(
      isSelected: [selectedIndex == 0, selectedIndex == 1],
      onPressed: onPressed,
      borderColor: Colors.transparent, // 去除邊框顏色
      selectedBorderColor: Colors.transparent, // 去除選中邊框顏色
      fillColor: Colors.transparent, // 去除背景顏色
      color: Colors.black, // 按鈕文字顏色
      selectedColor: Colors.black, // 選中時文字顏色
      highlightColor: Colors.transparent, // 去除點選時的高亮顏色
      splashColor: Colors.transparent, // 去除點擊時的水波紋效果
      hoverColor: Colors.transparent, // 去除鼠懸停在按鈕上時顯示的顏色。
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Image.asset(
              selectedIndex == 0
                  ? 'assets/03_APP_訂單/L_btn_b.png'
                  : 'assets/03_APP_訂單/L_btn_w.png',
              height: screenWidth * 0.08,
              fit: BoxFit.contain,
            ),
            Text(
              ' 訂單進度',
              style: TextStyle(
                color: Colors.black,
                fontSize: screenWidth * 0.05,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        Stack(
          alignment: Alignment.center,
          children: [
            Image.asset(
              selectedIndex == 1
                  ? 'assets/03_APP_訂單/R_btn_b.png'
                  : 'assets/03_APP_訂單/R_btn_w.png',
              height: screenWidth * 0.08,
              fit: BoxFit.contain,
            ),
            Text(
              '進行訂單',
              style: TextStyle(
                color: Colors.black,
                fontSize: screenWidth * 0.05,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ], // 去除點擊時的水波紋效果
    );
  }
}
