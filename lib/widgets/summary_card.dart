import 'package:flutter/material.dart';

class SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final double screenWidth;

  const SummaryCard({
    super.key,
    required this.title,
    required this.value,
    required this.screenWidth,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
        alignment: Alignment.center,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.03,
          vertical: screenWidth * 0.02,
        ),
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/03_APP_訂單/進行訂單/way_01.png'),
            fit: BoxFit.contain,
          ),
          // borderRadius: BorderRadius.all(Radius.circular(30)),
        ),
        // decoration: BoxDecoration(
        // margin: EdgeInsets.symmetric(vertical: screenWidth * 0.02),
        // padding: EdgeInsets.all(screenWidth * 0.03),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: screenWidth * 0.04,
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: screenWidth * 0.04,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
