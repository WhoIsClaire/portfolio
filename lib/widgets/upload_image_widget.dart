import 'package:flutter/material.dart';
import 'dart:io'; // 確保導入 File 類

class UploadImageWidget extends StatelessWidget {
  final List<File?> images;
  final List<bool> isUploading;
  final List<double> uploadProgress;
  final Function(int) onPickImage;
  const UploadImageWidget({
    super.key,
    required this.images,
    required this.isUploading,
    required this.uploadProgress,
    required this.onPickImage,
  });
  @override
  Widget build(BuildContext context) {
    List<String> uploadTitles = [
      '身份證正面',
      '身份證反面',
      '工作證明',
      '薪資證明',
      '財力證明照',
      '存款簿封面',
    ];
    return Column(
      children:
          uploadTitles.asMap().entries.map((entry) {
            int index = entry.key;
            String title = entry.value;
            return _buildUploadImageBox(title, index);
          }).toList(),
    );
  }

  Widget _buildUploadImageBox(String title, int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => onPickImage(index),
            child: Container(
              height: 160,
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child:
                    isUploading[index]
                        ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              value: uploadProgress[index],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${(uploadProgress[index] * 100).toStringAsFixed(0)}%',
                            ),
                          ],
                        )
                        : images[index] == null
                        ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(
                              Icons.cloud_upload,
                              size: 40,
                              color: Colors.grey,
                            ),
                            Text(
                              '請開啟相機或從相簿中選擇相片',
                              style: TextStyle(color: Colors.black87),
                            ),
                            SizedBox(height: 4),
                            Text(
                              '文件大小請勿超過 10 MB',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        )
                        : ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            images[index]!,
                            width: double.infinity,
                            height: 160,
                            fit: BoxFit.cover,
                          ),
                        ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              '*點選上方區域上傳 $title 圖片',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}
