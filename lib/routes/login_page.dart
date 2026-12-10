import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:test7/providers/auth_provider.dart';
import 'package:test7/repositories/demo_repository.dart';
import 'package:test7/routes/home_page.dart';
import 'package:test7/widgets/header_widget.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final FocusNode phoneFocusNode = FocusNode();
  final FocusNode passwordFocusNode = FocusNode();
  bool _isLoading = false;

  @override
  void dispose() {
    phoneController.dispose();
    passwordController.dispose();
    phoneFocusNode.dispose();
    passwordFocusNode.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final session = await context.read<DemoRepository>().login(
        phoneController.text,
        passwordController.text,
      );

      if (!mounted) return;
      if (session == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('帳號或密碼錯誤')));
        return;
      }
      if (session.user.requiresPasswordReset) {
        await context.read<DemoRepository>().logout();
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('本機示範帳號不支援重設密碼')));
        return;
      }

      final authProvider = context.read<AuthProvider>();
      authProvider.setDemoSession(true);
      authProvider.setToken(session.token);
      authProvider.setAccount(session.user.account);
      authProvider.setQrName(session.qrName);
      authProvider.setQrLink(session.qrLink);
      authProvider.setServiceLink(session.serviceLink);
      authProvider.setQrImg(session.qrImage);
      authProvider.setHasVideo(session.hasVideo);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('登入失敗: $error')));
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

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
                                onPressed: _isLoading ? null : _handleLogin,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  child: Text(
                                    _isLoading ? '登入中...' : '登 入',
                                    style: const TextStyle(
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
