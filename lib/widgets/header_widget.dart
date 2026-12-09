import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart'; // 根據你的實際路徑

class HeaderWidget extends StatelessWidget {
  final double screenWidth;

  const HeaderWidget({super.key, required this.screenWidth});

  @override
  Widget build(BuildContext context) {
    final companyName = Provider.of<AuthProvider>(context).companyName;
    return Container(
      margin: EdgeInsets.all(screenWidth * 0.02),
      child: Column(
        children: [
          Stack(
            children: [
              Center(
                child: Text(
                  companyName ?? '公司名稱',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: screenWidth * 0.06,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
