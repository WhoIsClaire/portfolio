import 'package:flutter/material.dart';
import 'package:test7/constants/error_codes.dart';
import 'package:test7/main.dart';
import 'package:test7/routes/home_page.dart';
import 'package:test7/routes/login_page.dart';
import 'package:test7/routes/order_page.dart';
import 'package:test7/routes/personal_page.dart';
import 'package:test7/routes/plan_page.dart';
import 'package:test7/services/login_service.dart';
import 'package:provider/provider.dart';
import 'package:test7/providers/auth_provider.dart';
import 'package:test7/services/logout_service.dart';
import 'package:test7/services/upt_password_service.dart';
import 'package:test7/widgets/header_widget.dart';

class ResetPasswordPage extends StatelessWidget {
  ResetPasswordPage({super.key, required this.token});

  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController newPasswordConfirmController =
      TextEditingController();
  final FocusNode newPasswordFocusNode = FocusNode();
  final FocusNode newPasswordConfirmFocusNode = FocusNode();
  final String token;

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return Scaffold(
          resizeToAvoidBottomInset: true, // 確保頁面會自動調整避免被鍵盤遮擋
          body: Stack(
            children: [
              SingleChildScrollView(
                // physics: BouncingScrollPhysics(), // 加入滑動效果
                child: Container(
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/00_APP_註冊登入/top_bg.png'),
                      fit: BoxFit.contain,
                      alignment: Alignment.topCenter,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.arrow_back,
                              color: Colors.white,
                            ),
                            onPressed: () {
                              Navigator.pop(context);
                            },
                          ),
                        ],
                      ),
                      HeaderWidget(screenWidth: screenWidth),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.08,
                        ),
                        child: Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          elevation: 5,
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  '重設密碼',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 20),
                                const Text(
                                  '* 設定新密碼',
                                  style: TextStyle(fontSize: 16),
                                ),
                                TextField(
                                  controller: newPasswordController,
                                  focusNode: newPasswordFocusNode, // 為電話輸入框設置焦點
                                  keyboardType: TextInputType.visiblePassword,
                                  obscureText: true, // 隱藏密碼輸入
                                  decoration: InputDecoration(
                                    hintText: '請輸入密碼',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                const Text(
                                  '* 再次確認新密碼',
                                  style: TextStyle(fontSize: 16),
                                ),
                                TextField(
                                  controller: newPasswordConfirmController,
                                  focusNode:
                                      newPasswordConfirmFocusNode, // 為密碼輸入框設置焦點
                                  obscureText: true,
                                  decoration: InputDecoration(
                                    hintText: '請輸入密碼',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.blue,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                    ),
                                    onPressed: () async {
                                      try {
                                        final uptPasswordService =
                                            UptPasswordService();
                                        final success = await uptPasswordService
                                            .uptPassword(
                                              token,
                                              newPasswordController.text,
                                              newPasswordConfirmController.text,
                                            );

                                        if (success) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text('設定密碼成功，請重新登入'),
                                            ),
                                          );
                                          //執行登出
                                          try {
                                            final logoutService =
                                                LogoutService();
                                            final success = await logoutService
                                                .logout(token);

                                            if (success) {
                                              // 清除 token
                                              Provider.of<AuthProvider>(
                                                context,
                                                listen: false,
                                              ).setToken(null);
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(content: Text('已登出')),
                                              );
                                            } else {
                                              Provider.of<AuthProvider>(
                                                context,
                                                listen: false,
                                              ).setToken(null);
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text('登出錯誤，強制登出'),
                                                ),
                                              );
                                            }
                                          } catch (e) {
                                            print('Logout failed: $e');
                                          }
                                          showDialog(
                                            context: context,
                                            barrierDismissible: false, // 禁止點擊外部關閉
                                            builder:
                                                (context) => AlertDialog(
                                                  title: Text('提示'),
                                                  content: Text('設定密碼成功，請重新登入'),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () {
                                                        // Navigator.of(
                                                        //   context,
                                                        // ).pop(); // 關閉彈窗
                                                        // // 這裡可以加上跳轉或其他動作

                                                        Navigator.pushReplacement(
                                                          context,
                                                          MaterialPageRoute(
                                                            builder:
                                                                (context) =>
                                                                    LoginPage(),
                                                          ),
                                                        );
                                                      },
                                                      child: Text('確定'),
                                                    ),
                                                  ],
                                                ),
                                          );
                                        } else {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text('密碼重設失敗'),
                                            ),
                                          );
                                        }
                                      } catch (e) {
                                        String errorMsg = '密碼重設失敗';
                                        // 直接將 e 轉成 int
                                        int? code = int.tryParse(e.toString());
                                        if (code != null) {
                                          errorMsg = ErrorCodes.getMessage(
                                            code,
                                          );
                                        } else {
                                          errorMsg = e.toString();
                                        }
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(content: Text(' $errorMsg')),
                                        );
                                        print('登入失敗: $errorMsg');
                                      }
                                    },
                                    child: const Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      child: Text(
                                        '送出',
                                        style: TextStyle(
                                          fontSize: 18,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
