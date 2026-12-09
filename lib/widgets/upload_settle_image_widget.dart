import 'dart:io';
import 'package:flutter/material.dart';

class UploadSettleImageWidget extends StatelessWidget {
  final File? image;
  final bool isUploading;
  final double uploadProgress;
  final VoidCallback onPickImage;

  const UploadSettleImageWidget({
    super.key,
    required this.image,
    required this.isUploading,
    required this.uploadProgress,
    required this.onPickImage,
  });

  @override
  Widget build(BuildContext context) {
    String title = '上傳明細';
    return _buildUploadImageBox(title);
  }

  Widget _buildUploadImageBox(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 標題文字
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          // 點擊上傳圖片區域
          GestureDetector(
            onTap: onPickImage,
            child: Container(
              constraints: const BoxConstraints(minHeight: 160, maxHeight: 300),
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child:
                    isUploading
                        ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(value: uploadProgress),
                            const SizedBox(height: 8),
                            Text(
                              '${(uploadProgress * 100).toStringAsFixed(0)}%',
                            ),
                          ],
                        )
                        : image == null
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
                            image!,
                            fit: BoxFit.contain,
                            width: double.infinity,
                          ),
                        ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          // 提示文字
          Center(
            child: Text(
              '*點選上方區域上傳 $title 圖片',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}