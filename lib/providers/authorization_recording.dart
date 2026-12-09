import 'dart:async'; // 引入 Timer
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:video_player/video_player.dart';
import 'package:path_provider/path_provider.dart';

// RecordScreen：錄影畫面，供使用者進行 3 秒錄影，錄影後可跳轉預覽頁面
class RecordScreen extends StatefulWidget {
  const RecordScreen({super.key});

  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

// _RecordScreenState：此 State 負責管理相機初始化、錄影與影片存檔等操作
class _RecordScreenState extends State<RecordScreen> {
  CameraController? _controller;
  bool isRecording = false;
  File? savedFile;
  Timer? _timer; // 用於倒數計時
  double _percentage = 0; // 百分比

  @override
  void initState() {
    super.initState();
    _initializeCamera(); // 初始化相機
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      final frontCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
      );
      _controller = CameraController(
        frontCamera,
        ResolutionPreset.high,
        enableAudio: true,
      );
      await _controller!.initialize();
      if (mounted) setState(() {});
    } catch (e) {
      print("初始化相機失敗: $e");
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _timer?.cancel(); // 取消計時器
    super.dispose();
  }

  // 開始錄影並顯示百分比倒數
  Future<void> _startRecording() async {
    setState(() {
      isRecording = true;
      _percentage = 0; // 重置百分比
    });

    const int totalDurationMs = 3000; // 錄影總時長：3 秒（3000 毫秒）
    int elapsedMs = 0;

    await _controller!.startVideoRecording(); // 開始錄影

    // 啟動計時器，每 30 毫秒更新一次百分比
    _timer = Timer.periodic(Duration(milliseconds: 30), (timer) {
      elapsedMs += 30; // 累加時間
      double percent = (elapsedMs / totalDurationMs) * 100;
      if (percent > 100) percent = 100;

      setState(() {
        _percentage = percent; // 更新 UI
      });

      // 錄影結束
      if (elapsedMs >= totalDurationMs) {
        _timer?.cancel(); // 停止 Timer
        _stopRecording(); // 停止錄影並跳轉預覽
      }
    });
  }

  // 停止錄影並儲存影片
  Future<void> _stopRecording() async {
    final XFile file = await _controller!.stopVideoRecording(); // 停止錄影
    final directory = await getApplicationDocumentsDirectory();
    final path =
        '${directory.path}/video_${DateTime.now().millisecondsSinceEpoch}.mp4';
    savedFile = await File(file.path).copy(path); // 儲存影片

    if (!mounted) return;

    // 跳轉預覽頁面
    final File? confirmedFile = await Navigator.push<File?>(
      context,
      MaterialPageRoute(
        builder:
            (_) => VideoPreviewPage(
              videoFile: savedFile!,
              showConfirmButtons: true,
            ),
      ),
    );

    if (confirmedFile != null) {
      Navigator.pop(context, confirmedFile); // 傳回確認影片
    } else {
      // 若取消確認，重設狀態與重新初始化相機
      setState(() {
        isRecording = false;
        savedFile = null;
      });
      _initializeCamera();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null || !_controller!.value.isInitialized) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(title: Text("錄影畫面")),
      body: Stack(
        children: [
          CameraPreview(_controller!), // 相機畫面
          Center(
            child: Image.asset(
              'assets/04_APP_個人資料/身份辨識/face_line.png', // 替換為您的圖片路徑
              width: screenWidth * 0.9,
              height: screenWidth * 0.9,
              fit: BoxFit.contain,
            ),
          ),
          // 顯示倒數百分比文字
          if (isRecording)
            Positioned(
              top: 50,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  '${_percentage.toStringAsFixed(0)}%', // 顯示百分比
                  style: TextStyle(
                    fontSize: 48,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          if (!isRecording)
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.only(bottom: 30),
                child: ElevatedButton(
                  onPressed: _startRecording,
                  child: Text("開始錄影 3 秒"),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// 預覽頁面：用來預覽錄製完成的影片
class VideoPreviewPage extends StatefulWidget {
  final File videoFile;
  final bool showConfirmButtons;

  const VideoPreviewPage({
    super.key,
    required this.videoFile,
    this.showConfirmButtons = false,
  });

  @override
  State<VideoPreviewPage> createState() => _VideoPreviewPageState();
}

class _VideoPreviewPageState extends State<VideoPreviewPage> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.file(widget.videoFile)
      ..initialize().then((_) {
        setState(() {});
        _controller.play(); // 自動播放
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _confirmVideo() {
    Navigator.pop(context, widget.videoFile); // 回傳確認的影片
  }

  void _retakeVideo() {
    Navigator.pop(context, null); // 回傳 null 表示重拍
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("影片預覽")),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child:
                  _controller.value.isInitialized
                      ? AspectRatio(
                        aspectRatio: _controller.value.aspectRatio,
                        child: VideoPlayer(_controller),
                      )
                      : CircularProgressIndicator(),
            ),
          ),
          if (widget.showConfirmButtons) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _retakeVideo,
                  icon: Icon(Icons.replay),
                  label: Text("重新錄影"),
                ),
                ElevatedButton.icon(
                  onPressed: _confirmVideo,
                  icon: Icon(Icons.check),
                  label: Text("確認錄影檔"),
                ),
              ],
            ),
            SizedBox(height: 20),
          ],
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            _controller.value.isPlaying
                ? _controller.pause()
                : _controller.play();
          });
        },
        child: Icon(
          _controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
        ),
      ),
    );
  }
}
