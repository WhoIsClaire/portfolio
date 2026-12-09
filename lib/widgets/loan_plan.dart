import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:test7/routes/personal_page.dart';
import 'package:test7/widgets/disable_button.dart';
import 'package:test7/widgets/fixed_plan_dalog.dart';
import 'package:test7/widgets/flexibled_plan_dialog.dart';
import 'package:test7/widgets/cupertino_slider.dart';
import 'package:test7/widgets/button_style01.dart';

class LoanPlan extends StatefulWidget {
  final double screenWidth; // 螢幕寬度
  final String loanReady;
  final Map<String, dynamic> planData; // 計畫的數據
  const LoanPlan(this.screenWidth, this.planData, this.loanReady, {super.key});
  @override
  State<LoanPlan> createState() => _LoanPlanState();
}

class _LoanPlanState extends State<LoanPlan> {
  double _loanAmount = 500; // 預設貸款金額
  final TextEditingController _controller = TextEditingController();
  @override
  void initState() {
    super.initState();
    // 使用 planData 中的 nAmountMin 初始化貸款金額
    _loanAmount =
        double.tryParse(widget.planData['nAmountMin'].toString()) ?? 500;
    _controller.text = NumberFormat('#,###').format(_loanAmount.toInt());
  }

  // 更新貸款金額
  void _updateLoanAmount(double value) {
    setState(() {
      _loanAmount = value;
      _controller.text = NumberFormat('#,###').format(value.toInt());
      _controller.selection = TextSelection.fromPosition(
        TextPosition(offset: _controller.text.length),
      );
    });
  }

  // 處理文本改變事件
  void _onTextChanged(String value) {
    final parsedValue = double.tryParse(value.replaceAll(',', ''));
    if (parsedValue != null) {
      double nAmountMin =
          double.tryParse(widget.planData['nAmountMin'].toString()) ?? 0;
      double nAmountMax =
          double.tryParse(widget.planData['nAmountMax'].toString()) ??
          double.infinity;
      if (parsedValue < nAmountMin) {
        // 如果小於最小值，設置為最小值
        setState(() {
          _loanAmount = nAmountMin; // 更新為最小值
          _controller.text = NumberFormat('#,###').format(_loanAmount.toInt());
          _controller.selection = TextSelection.fromPosition(
            TextPosition(offset: _controller.text.length),
          );
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('金額不能小於最小貸款額度：${nAmountMin.toInt()}元')),
        );
      } else if (parsedValue > nAmountMax) {
        // 如果大於最大值，設置為最大值
        setState(() {
          _loanAmount = nAmountMax; // 更新為最大值
          _controller.text = NumberFormat('#,###').format(_loanAmount.toInt());
          _controller.selection = TextSelection.fromPosition(
            TextPosition(offset: _controller.text.length),
          );
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('金額不能大於最大貸款額度：${nAmountMax.toInt()}元')),
        );
      } else {
        // 如果在範圍內，正常更新
        setState(() {
          _loanAmount = parsedValue; // 更新貸款金額
          _controller.text = NumberFormat('#,###').format(_loanAmount.toInt());
          _controller.selection = TextSelection.fromPosition(
            TextPosition(offset: _controller.text.length),
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // 始終顯示的非固定式方案卡片
          if (widget.planData['nPlanType'] == '2')
            _flexiblePlanCard(
              widget.screenWidth,
              widget.planData,
              widget.loanReady,
            ),
          // 固定式方案卡片
          if (widget.planData['nPlanType'] == '1')
            _fixedPlanCard(
              widget.screenWidth,
              widget.planData,
              widget.loanReady,
            ),
        ],
      ),
    );
  }

  // 固定式方案卡片
  Widget _fixedPlanCard(
    double screenWidth,
    Map<String, dynamic> planData,
    String loanReady,
  ) {
    return Stack(
      children: [
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
          margin: EdgeInsets.all(screenWidth * 0.05),
          child: Padding(
            padding: EdgeInsets.all(screenWidth * 0.05),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  planData['sPlanName'],
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: screenWidth * 0.05),
                Container(height: 1, color: Colors.grey[400]),
                SizedBox(height: screenWidth * 0.05),
                Text(
                  '額度：${planData['nAmount'] ?? '尚未設定'}元',
                  style: const TextStyle(fontSize: 14, color: Colors.black),
                ),
                SizedBox(height: screenWidth * 0.05),
                Text(
                  planData['sPlanContent'] ?? '',
                  style: const TextStyle(fontSize: 14, color: Colors.black),
                ),
                SizedBox(height: screenWidth * 0.05),
                if (planData['nClick'] == '0')
                  DisabledButton(title: '未符合資格')
                else
                  ButtonStyle01(
                    title: '我要申請',
                    onPressed: () {
                      if (loanReady == 'ready') {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            // 顯示已上傳的明細
                            return FixedPlanDialog(
                              planId: planData['nId'],
                              planName: planData['sPlanName'],
                              nAmount: planData['nAmount'],
                              nPercent: planData['nPercent'],
                              nActiveFee: planData['nActiveFee'],
                              nFee: planData['nFee'],
                              nAccMoney: planData['nAccMoney'],
                              nRepayDay: planData['nRepayDay'],
                            );
                          },
                        );
                      } else {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return Dialog(
                              backgroundColor: Colors.transparent, // 對話框背景設為透明
                              child: GestureDetector(
                                onTap: () => Navigator.pop(context),
                                child: Container(
                                  color: Colors.transparent,
                                  // 內層 GestureDetector：避免點擊對話框內容時也關閉對話框
                                  child: GestureDetector(
                                    onTap: () {},
                                    child: Card(
                                      clipBehavior: Clip.antiAlias,
                                      margin: EdgeInsets.zero,
                                      elevation: 4,
                                      child: Padding(
                                        padding: EdgeInsets.all(
                                          screenWidth * 0.05,
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            // 對話框標題
                                            const Text(
                                              '請先填寫個人資料後，再進行借款申請。',
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            SizedBox(
                                              height: screenWidth * 0.02,
                                            ),
                                            SizedBox(
                                              width: screenWidth * 0.6,
                                              child: ElevatedButton(
                                                onPressed: () {
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder:
                                                          (context) =>
                                                              PersonalPage(),
                                                    ),
                                                  );
                                                },
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: Colors.grey,
                                                ),
                                                child: const Text(
                                                  '了解',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                          // ScaffoldMessenger.of(context).showSnackBar(
                          //   const SnackBar(content: Text('尚未開通貸款服務，請先完成個人資料')),
                        );
                      }
                    },
                  ),
              ],
            ),
          ),
          // ),

          //   ],
        ),

        // 當方案狀態為申請中 0:否 1:是時覆蓋一層黑色半透明遮罩
        if (planData['nHasOrder'] == 1)
          Positioned.fill(
            child: Container(
              margin: EdgeInsets.all(screenWidth * 0.05),

              // padding: EdgeInsets.all(screenWidth * 0.05),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.8), // 半透明黑色
                borderRadius: BorderRadius.circular(12), // 跟 Card 一樣的圓角
              ),
              child: Center(
                child: Text(
                  '已申請',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: screenWidth * 0.04,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  // 非固定式方案卡片
  Widget _flexiblePlanCard(
    double screenWidth,
    Map<String, dynamic> planData,
    String loanReady,
  ) {
    return Stack(
      children: [
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
          margin: EdgeInsets.all(screenWidth * 0.05),
          child: Padding(
            padding: EdgeInsets.all(screenWidth * 0.05),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  planData['sPlanName'],
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  height: 1,
                  color: Colors.grey[400],
                  margin: EdgeInsets.symmetric(
                    vertical: screenWidth * 0.02,
                    horizontal: screenWidth * 0.01,
                  ),
                ),
                Container(
                  height: screenWidth * 0.07,
                  width: screenWidth * 0.4,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.5),
                        spreadRadius: 1,
                        blurRadius: 2,
                        offset: const Offset(-1, 0),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _controller,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: false,
                    ),
                    textAlign: TextAlign.center,
                    textAlignVertical: TextAlignVertical.center,
                    onSubmitted: _onTextChanged,
                    style: TextStyle(
                      fontSize: screenWidth * 0.04,
                      color: Colors.black,
                    ),
                    decoration: InputDecoration(
                      hintText: '輸入貸款金額',
                      floatingLabelBehavior: FloatingLabelBehavior.auto,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: const BorderSide(color: Colors.grey),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: const BorderSide(color: Colors.grey),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: const BorderSide(color: Colors.grey),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 15,
                        horizontal: 20,
                      ),
                    ),
                  ),
                ),
                CupertinoSliderWidget(
                  value: _loanAmount,
                  min: double.tryParse(planData['nAmountMin'].toString()) ?? 0,
                  max:
                      double.tryParse(planData['nAmountMax'].toString()) ??
                      1000000,
                  onChanged: _updateLoanAmount,
                ),
                SizedBox(height: screenWidth * 0.001),
                Text(
                  planData['sPlanContent'],
                  style: TextStyle(fontSize: 14, color: Colors.black),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: screenWidth * 0.05),
                if (planData['nClick'] == '0')
                  DisabledButton(title: '未符合資格')
                else
                  ButtonStyle01(
                    title: '我要申請',
                    onPressed: () {
                      if (loanReady == 'ready') {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return FlexiblePlanDialog(
                              planId: planData['nId'],
                              planName: planData['sPlanName'],
                              value: _loanAmount, //換為 double
                              nAmountMin:
                                  double.tryParse(
                                    planData['nAmountMin'].toString(),
                                  ) ??
                                  0, // 轉換為 double
                              nAmountMaxLimit:
                                  double.tryParse(
                                    planData['nAmountMaxLimit'].toString(),
                                  ) ??
                                  0, // 轉換為 double
                              nPercent: planData['nPercent'],
                              nActiveFee: planData['nActiveFee'],
                              nFee: planData['nFee'],
                              nAccMoney: planData['nAccMoney'],
                              nRepayDay: planData['nRepayDay'],
                              // nClick: planData['nClick'],
                            );
                          },
                        );
                      } else {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return Dialog(
                              backgroundColor: Colors.transparent, // 對話框背景設為透明
                              child: GestureDetector(
                                onTap: () => Navigator.pop(context),
                                child: Container(
                                  color: Colors.transparent,
                                  // 內層 GestureDetector：避免點擊對話框內容時也關閉對話框
                                  child: GestureDetector(
                                    onTap: () {},
                                    child: Card(
                                      clipBehavior: Clip.antiAlias,
                                      margin: EdgeInsets.zero,
                                      elevation: 4,
                                      child: Padding(
                                        padding: EdgeInsets.all(
                                          screenWidth * 0.08,
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            // 對話框標題
                                            Center(
                                              child: Text(
                                                '請先填寫個人資料後，再進行借款申請！',
                                                style: TextStyle(
                                                  fontSize: screenWidth * 0.04,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            SizedBox(
                                              height: screenWidth * 0.02,
                                            ),
                                            SizedBox(
                                              width: screenWidth * 0.4,
                                              child: ElevatedButton(
                                                onPressed: () {
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder:
                                                          (context) =>
                                                              PersonalPage(),
                                                    ),
                                                  );
                                                },
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: Colors.grey,
                                                ),
                                                child: Text(
                                                  '了解',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize:
                                                        screenWidth * 0.04,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                          // ScaffoldMessenger.of(context).showSnackBar(
                          //   const SnackBar(content: Text('尚未開通貸款服務，請先完成個人資料')),
                        );
                      }
                    },
                  ),
              ],
            ),
          ),
        ),

        // 當方案狀態為申請中 0:否 1:是時覆蓋一層黑色半透明遮罩
        if (planData['nHasOrder'] == 1)
          Positioned.fill(
            child: Container(
              margin: EdgeInsets.all(screenWidth * 0.05),

              // padding: EdgeInsets.all(screenWidth * 0.05),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.8), // 半透明黑色
                borderRadius: BorderRadius.circular(12), // 跟 Card 一樣的圓角
              ),
              child: Center(
                child: Text(
                  '已申請',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: screenWidth * 0.04,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
