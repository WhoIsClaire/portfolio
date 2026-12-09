import 'package:flutter/material.dart';
import 'package:test7/constants/error_codes.dart';
import 'package:test7/main.dart';
import 'package:test7/routes/home_page.dart';
import 'package:test7/routes/order_page.dart';
import 'package:test7/routes/personal_page.dart';
import 'package:test7/routes/plan_page.dart';
import 'package:test7/routes/reset_password_page.dart';
import 'package:test7/services/login_service.dart';
import 'package:provider/provider.dart';
import 'package:test7/providers/auth_provider.dart';
import 'package:test7/widgets/header_widget.dart';

class LoginPage extends StatelessWidget {
  LoginPage({super.key});
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final FocusNode phoneFocusNode = FocusNode();
  final FocusNode passwordFocusNode = FocusNode();

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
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
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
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
                              '登入會員',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 20),
                            const Text('* 電話', style: TextStyle(fontSize: 16)),
                            TextField(
                              controller: phoneController,
                              focusNode: phoneFocusNode, // 為電話輸入框設置焦點
                              keyboardType: TextInputType.phone,
                              decoration: InputDecoration(
                                hintText: '請輸入電話號碼',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            const Text('* 密碼', style: TextStyle(fontSize: 16)),
                            TextField(
                              controller: passwordController,
                              focusNode: passwordFocusNode, // 為密碼輸入框設置焦點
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
                                    final loginService = LoginService();
                                    final userData = await loginService.login(
                                      phoneController.text,
                                      passwordController.text,
                                    );
                                    if (userData != null) {
                                      // 存入 Provider
                                      Provider.of<AuthProvider>(
                                        context,
                                        listen: false,
                                      ).setToken(userData.token);
                                      Provider.of<AuthProvider>(
                                        context,
                                        listen: false,
                                      ).setAccount(phoneController.text);
                                      Provider.of<AuthProvider>(
                                        context,
                                        listen: false,
                                      ).setQrName(userData.qrName);
                                      Provider.of<AuthProvider>(
                                        context,
                                        listen: false,
                                      ).setQrLink(userData.qrLink);
                                      Provider.of<AuthProvider>(
                                        context,
                                        listen: false,
                                      ).setServiceLink(userData.serviceLink);
                                      Provider.of<AuthProvider>(
                                        context,
                                        listen: false,
                                      ).setQrImg(userData.qrImg);
                                      Provider.of<AuthProvider>(
                                        context,
                                        listen: false,
                                      ).setHasVideo(userData.hasVideo);
                                      //0:正常 1:重設密碼
                                      if (userData.resetPw == 0) {
                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                            builder:
                                                (context) => const HomePage(),
                                          ),
                                        );
                                      } else {
                                        // ResetPasswordPage();
                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                            builder:
                                                (context) => ResetPasswordPage(
                                                  token: userData.token,
                                                ),
                                          ),
                                        );
                                      }
                                    } else {
                                      print('userData == null');
                                    }
                                  } catch (e) {
                                    String errorMsg = '登入失敗';
                                    // 直接將 e 轉成 int
                                    int? code = int.tryParse(e.toString());
                                    if (code != null) {
                                      errorMsg = ErrorCodes.getMessage(code);
                                    } else {
                                      errorMsg = e.toString();
                                    }
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(' $errorMsg')),
                                    );
                                    print('登入失敗: $errorMsg');
                                  }
                                },
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  child: Text(
                                    '登 入',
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
  }
}
