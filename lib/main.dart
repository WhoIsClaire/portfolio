import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:test7/services/permission_service.dart'; // 授權服務
import 'package:test7/providers/auth_provider.dart';
import 'package:test7/providers/demo_loan_review_provider.dart';
import 'package:test7/repositories/demo_repository.dart';
import 'routes/home_page.dart'; // 引入首頁
import 'routes/plan_page.dart'; // 引入計劃頁面
import 'routes/order_page.dart'; // 引入訂單頁面
import 'routes/personal_page.dart'; // 引入個人頁面

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        Provider<DemoRepository>(create: (_) => DemoRepository()),
        ChangeNotifierProvider(
          create:
              (context) => DemoLoanReviewProvider(
                repository: context.read<DemoRepository>(),
              ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '借貸',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue.shade300),
        useMaterial3: true,
      ),
      // home: const SplashScreen(), // 進入啟動畫面
      home: const MyHomePage(),
    );
  }
}

// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key});
//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen> {
//   double _opacity = 0.0;
//   final PermissionService _permissionService = PermissionService();

//   @override
//   void initState() {
//     super.initState();
//     // _checkPermissions();
//     // _startAnimation();
//   }

// void _showPermissionDialog() {
//   Future.delayed(const Duration(milliseconds: 500), () {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: const Text("權限授權"),
//           content: const Text("請授權應用程式以獲取必要的功能。"),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(),
//               child: const Text("確定"),
//             ),
//           ],
//         );
//       },
//     );
//   });
// }

// void _startAnimation() {
//   Future.delayed(const Duration(milliseconds: 500), () {
//     setState(() {
//       _opacity = 1.0;
//     });
//   });
//   Future.delayed(const Duration(seconds: 2), () {
//     Navigator.of(context).pushReplacement(
//       MaterialPageRoute(builder: (context) => const MyHomePage()),
//     );
//   });
// }

//   @override
//   Widget build(BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final screenHeight = MediaQuery.of(context).size.height;

//     return Scaffold(
//       body: Center(
//         child: AnimatedOpacity(
//           opacity: _opacity,
//           duration: const Duration(seconds: 1),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               // Image.asset(
//               //   'assets/00_APP_loading/logo.png',
//               //   width: 100,
//               //   height: 100,
//               // ),
//               // const SizedBox(height: 20),
//               Text(
//                 '載入中......',
//                 style: TextStyle(
//                   fontSize: screenWidth * 0.08,
//                   color: Colors.blue[200],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const HomePage(); // 預設進入首頁，其他頁面靠 BottomNavigationBar 切換
  }
}
