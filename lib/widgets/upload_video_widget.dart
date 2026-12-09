import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart'; // 確保導入 VideoPlayer
class UploadVideoWidget extends StatelessWidget {
  final File? confirmedVideoFile;
  final VideoPlayerController? videoController;
  final Function onRecordVideo;
  const UploadVideoWidget({
    super.key,
    required this.confirmedVideoFile,
    required this.videoController,
    required this.onRecordVideo,
  });
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '身份辨識',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => onRecordVideo(),
            child: Container(
              height: 160,
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: confirmedVideoFile != null && videoController?.value.isInitialized == true
                    ? SizedBox(
                        width: 100,
                        height: 100,
                        child: VideoPlayer(videoController!),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(
                            Icons.center_focus_weak,
                            size: 40,
                            color: Colors.grey,
                          ),
                          Text(
                            '為證明為本人註冊，請依指示進行身分辨識',
                            style: TextStyle(color: Colors.black87),
                          ),
                          SizedBox(height: 4),
                          Text(
                            '請脫下帽子、眼鏡、口罩，頭髮不要遮到眼睛',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: const Text(
              '*點選上方區域開始辨識',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}