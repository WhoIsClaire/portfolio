import 'package:flutter/material.dart';


//上傳合約
class UploadContractDialog extends StatelessWidget {
  const UploadContractDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("上傳合約", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {}, // 下載範本邏輯
              child: const Text("下載範本", style: TextStyle(color: Colors.white)),
            ),
            const SizedBox(height: 16),
            Container(
              width: 150,
              height: 150,
              color: Colors.grey[200],
              child: const Icon(Icons.add, size: 50, color: Colors.grey),
            ),
            const Text("*點選上方區域上傳合約", style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text("提交", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
