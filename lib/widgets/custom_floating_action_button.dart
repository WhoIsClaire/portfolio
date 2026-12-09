import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class CustomFloatingActionButton extends StatelessWidget {
  final String? qrLink;
  const CustomFloatingActionButton({super.key, required this.qrLink});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () async {
        if (qrLink != null && qrLink!.isNotEmpty) {
          await launchUrl(Uri.parse(qrLink!));
        }
      },
      shape: const CircleBorder(),
      backgroundColor: Colors.transparent, // 按鈕背景為透明
      elevation: 8, // 陰影
      child: Image.asset('assets/00_APP_註冊登入/service.png'), // 按鈕的圖片
    );
  }
}
