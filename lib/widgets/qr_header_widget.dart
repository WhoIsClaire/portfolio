import 'package:flutter/material.dart';

class QrHeaderWidget extends StatelessWidget {
  final double screenWidth;
  final String? qrName;
  final String? qrImg;
  const QrHeaderWidget({
    super.key,
    required this.screenWidth,
    this.qrName,
    this.qrImg,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        qrImg != null && qrImg!.isNotEmpty
            ? Image.network(
              qrImg!,
              height: screenWidth * 0.15,
              errorBuilder:
                  (context, error, stackTrace) => Image.asset(
                    'assets/00_APP_註冊登入/qrcode.png',
                    height: screenWidth * 0.15,
                  ),
            )
            : Image.asset(
              'assets/00_APP_註冊登入/qrcode.png',
              height: screenWidth * 0.15,
            ),
        SizedBox(height: screenWidth * 0.01),
        Center(
          child: Text(
            qrName ?? 'YS 借貸',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: screenWidth * 0.06,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
