import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:test7/providers/auth_provider.dart';
import 'package:test7/routes/login_page.dart';
import '../routes/home_page.dart';
import '../routes/plan_page.dart';
import '../routes/order_page.dart';
import '../routes/personal_page.dart';

class CustomBottomNavigationBar extends StatelessWidget {
  final int currentIndex;

  const CustomBottomNavigationBar({super.key, required this.currentIndex});

  void _navigateIfAuthenticated(BuildContext context, Widget targetPage) {
    // 使用 Provider 獲取 AuthProvider
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (authProvider.token == null || authProvider.token!.isEmpty) {
      // 如果 token 為空，跳轉到登入頁面
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => LoginPage()),
      );
    } else {
      // 如果 token 存在，跳轉到目標頁面
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => targetPage),
      );
    }
  }

  void _onItemTapped(BuildContext context, int index) {
    if (index == currentIndex) return; // 避免重複導航

    Widget nextPage;
    switch (index) {
      case 0:
        // 首頁不需要驗證，直接跳轉
        nextPage = const HomePage();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => nextPage),
        );
        return; // 直接返回，不再執行後面的程式碼
      case 1:
        nextPage = const PlanPage();
        break;
      case 2:
        nextPage = const OrderPage();
        break;
      case 3:
        nextPage = const PersonalPage();
        break;
      default:
        return;
    }
    // 非首頁需要驗證，執行 _navigateIfAuthenticated
    _navigateIfAuthenticated(context, nextPage);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 底部背景圖片
        Positioned.fill(
          child: Image.asset(
            'assets/00_APP_註冊登入/foot_bg.png', // 你的底部背景圖片
            fit: BoxFit.fill, // 讓圖片填滿
          ),
        ),
        BottomNavigationBar(
          backgroundColor: Colors.transparent, // 讓 BottomNavigationBar 背景透明
          currentIndex: currentIndex,
          onTap: (index) => _onItemTapped(context, index),
          type: BottomNavigationBarType.fixed, // 讓標籤文字保持顯示
          selectedItemColor: Colors.white, // 選中時的文字顏色
          unselectedItemColor: Colors.white70, // 未選中時的文字顏色（可調整透明度）
          items: [
            BottomNavigationBarItem(
              icon: Image.asset('assets/01_APP_首頁/foot_home.png'),
              label: '首頁',
            ),
            BottomNavigationBarItem(
              icon: Image.asset('assets/01_APP_首頁/foot_plan.png'),
              label: '方案',
            ),
            BottomNavigationBarItem(
              icon: Image.asset('assets/01_APP_首頁/foot_order.png'),
              label: '訂單',
            ),
            BottomNavigationBarItem(
              icon: Image.asset('assets/01_APP_首頁/foot_id.png'),
              label: '個人資料',
            ),
          ],
        ),
      ],
    );
  }

  //   @override
  //   Widget build(BuildContext context) {
  //     return Stack(
  //       children: [
  //         // 底部背景圖片
  //         Positioned.fill(
  //           child: Image.asset(
  //             'assets/00_APP_註冊登入/foot_bg.png', // 你的底部背景圖片
  //             fit: BoxFit.fill, // 讓圖片填滿
  //           ),
  //         ),
  //         BottomNavigationBar(
  //           backgroundColor: Colors.transparent, // 讓 BottomNavigationBar 背景透明
  //           currentIndex: selectedIndex,
  //           onTap: onItemTapped,
  //           type: BottomNavigationBarType.fixed, // 讓標籤文字保持顯示
  //           selectedItemColor: Colors.white, // 選中時的文字顏色
  //           unselectedItemColor: Colors.white70, // 未選中時的文字顏色（可調整透明度）
  //           items: [
  //             BottomNavigationBarItem(
  //                 icon: _buildAdaptiveIcon('assets/01_APP_首頁/foot_home.png'),
  //                 label: '首頁'),
  //             BottomNavigationBarItem(
  //                 icon: _buildAdaptiveIcon('assets/01_APP_首頁/foot_plan.png'),
  //                 label: '方案'),
  //             BottomNavigationBarItem(
  //                 icon: _buildAdaptiveIcon('assets/01_APP_首頁/foot_order.png'),
  //                 label: '訂單'),
  //             BottomNavigationBarItem(
  //                 icon: _buildAdaptiveIcon('assets/01_APP_首頁/foot_id.png'),
  //                 label: '個人資料'),
  //           ],
  //         ),
  //       ],
  //     );
  //   }
  /// **圖片圖標自適應 Widget**
  Widget _buildAdaptiveIcon(String assetPath) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 8.0,
        vertical: 8.0,
      ), // 設定左右外邊距
      child: LayoutBuilder(
        builder: (context, constraints) {
          double iconSize = constraints.maxWidth * 0.1; // 根據螢幕寬度自適應大小
          iconSize = iconSize.clamp(20.0, 45.0); // 限制最小 20px，最大 45px
          return Image.asset(assetPath, width: iconSize, height: iconSize);
        },
      ),
    );
  }
}
