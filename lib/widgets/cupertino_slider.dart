import 'package:flutter/material.dart';

// import 'package:intl/intl.dart'; // 導入 intl 包
class CupertinoSliderWidget extends StatefulWidget {
  final double value; // 當前值
  final double min; // 最小值
  final double max; // 最大值
  final ValueChanged<double> onChanged; // 當值改變時的回調
  const CupertinoSliderWidget({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });
  @override
  State<CupertinoSliderWidget> createState() => _CupertinoSliderWidgetState();
}

class _CupertinoSliderWidgetState extends State<CupertinoSliderWidget> {
  late double _currentValue; // 當前滑桿的值
  @override
  void initState() {
    super.initState();
    _currentValue = widget.value; // 初始化值
  }

  @override
  void didUpdateWidget(covariant CupertinoSliderWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 當外部值改變時，同步內部狀態
    if (oldWidget.value != widget.value) {
      _currentValue = widget.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width; // 獲取螢幕寬度
    return Row(
      mainAxisAlignment: MainAxisAlignment.center, // 將子項目置中
      children: [
        // 左側圖片
        Image.asset(
          'assets/02_APP_方案/理想貸款/coin01.png',
          width: screenWidth * 0.05, // 設定圖片寬度
          height: screenWidth * 0.05, // 設定圖片高度
          fit: BoxFit.contain,
        ),
        // SizedBox(width: screenWidth * 0.01), // 圖片和滑桿之間的間距
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: Colors.grey[350], // 活動軌道顏色
              inactiveTrackColor: Colors.grey[300], // 非活動軌道顏色
              thumbColor: Colors.white, // 拇指顏色
              trackHeight: 2.0, // 軌道高度
            ),
            child: Slider(
              value: _currentValue, // 當前值
              min: widget.min, // 最小值
              max: widget.max, // 最大值
              onChanged: (value) {
                setState(() {
                  // 更新當前值
                  if (value >= widget.min && value <= widget.max) {
                    _currentValue = value; // 直接更新為 double 類型的值
                  } else if (value < widget.min) {
                    _currentValue = widget.min; // 限制為最小值
                  } else if (value > widget.max) {
                    _currentValue = widget.max; // 限制為最大值
                  }
                });
                widget.onChanged(_currentValue); // 通知父組件變更
              },
            ),
          ),
        ),
        // SizedBox(width: screenWidth * 0.01), // 圖片和滑桿之間的間距
        // 右側圖片
        Image.asset(
          'assets/02_APP_方案/理想貸款/coin02.png',
          width: screenWidth * 0.05, // 設定圖片寬度
          height: screenWidth * 0.05, // 設定圖片高度
          fit: BoxFit.contain,
        ),
      ],
    );
  }
}
