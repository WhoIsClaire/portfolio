import 'package:flutter/material.dart';
import 'package:test7/constants/error_codes.dart';
import 'package:test7/routes/plan_page.dart';
import 'package:test7/widgets/qr_header_widget.dart';
import 'package:test7/widgets/custom_floating_action_button.dart';
import 'package:test7/widgets/user_data_fields_widget.dart';
import 'package:test7/widgets/header_widget.dart';
import 'package:test7/widgets/upload_image_widget.dart';
import 'package:test7/widgets/upload_video_widget.dart';
import 'dart:convert';
import 'dart:developer';
import 'dart:io'; // 確保導入 File 類
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:test7/widgets/loan_plan.dart';
import 'package:test7/providers/auth_provider.dart';
import 'package:test7/providers/authorization_api.dart';
import 'package:test7/providers/authorization_exception.dart';
import 'package:test7/providers/authorization_recording.dart';
import 'package:test7/models/demo_models.dart';
import 'package:test7/repositories/demo_repository.dart';
import 'package:test7/routes/login_page.dart';
import 'package:test7/services/get_user_data_service.dart';
import 'package:test7/services/upt_user_detail_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:test7/widgets/button_style01.dart';
import 'package:test7/widgets/button_style02.dart';
import 'package:test7/widgets/custom_bottom_navigation_bar.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart'; // 確保導入 VideoPlayer

class PersonalPage extends StatefulWidget {
  const PersonalPage({super.key});

  @override
  State<PersonalPage> createState() => _PersonalPageState();
}

class _PersonalPageState extends State<PersonalPage> {
  String? _token;
  String? _account;
  String? _qrName;
  String? _qrLink;
  String? _serviceLink;
  String? _qrImg;
  String? _loanReady;
  int? _hasVideo;
  Map<String, dynamic>? _userData;
  Map<String, dynamic>? _userBankData;
  UserProfile? _demoProfile;
  late AuthorizationService authService;
  final _formKey = GlobalKey<FormState>();
  final List<File?> _images = List.filled(6, null); // 存儲圖片的列表，最多6張圖片
  final List<bool> _isUploading = List.filled(6, false); // 每個圖片的上傳狀態
  final List<double> _uploadProgress = List.filled(6, 0.0); // 每個圖片的上傳進度
  File? _confirmedVideoFile;
  VideoPlayerController? _videoController;
  bool _isLoading = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      _token = authProvider.token;
      _account = authProvider.account;
      if (authProvider.isDemoSession) {
        _loadDemoProfile();
      } else if (_token != null && _account != null) {
        authService = AuthorizationService(account: _account!, token: _token!);
        _getUserData();
      } else {
        print("連線異常，請重新登入");
      }
    });
  }

  Future<void> _loadDemoProfile() async {
    final profile = await context.read<DemoRepository>().loadUserProfile();
    if (!mounted) return;
    setState(() {
      _demoProfile = profile;
    });
  }

  Future<void> _getUserData() async {
    try {
      final getUserDataService = GetUserDataService();
      final userData = await getUserDataService.getUserData(_token!);
      if (userData != null) {
        setState(() {
          _userData = userData['aDetail'];
          _userBankData = userData['aBank'];
        });
        if (userData['aBank']['sUpdateTime'] != '') {
          Provider.of<AuthProvider>(
            context,
            listen: false,
          ).setLoanReady('ready'); // 測試時 改成noReady
        } else {
          Provider.of<AuthProvider>(
            context,
            listen: false,
          ).setLoanReady('unReady');
        }
      } else {
        print('userData == null');
      }
    } catch (e) {
      String errorMsg = '獲取個人資料失敗';
      // 直接將 e 轉成 int
      int? code = int.tryParse(e.toString());
      if (code != null) {
        errorMsg = ErrorCodes.getMessage(code);
      } else {
        errorMsg = e.toString();
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(' $errorMsg')));
      print('獲取個人資料失敗: $errorMsg');
    }
  }

  Future<void> _pickImage(int index) async {
    final picker = ImagePicker();
    final pickedFile = await showDialog<File?>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('選擇圖片來源', textAlign: TextAlign.center),
          actions: [
            TextButton(
              onPressed: () async {
                final image = await picker.pickImage(
                  source: ImageSource.gallery,
                );
                Navigator.of(
                  context,
                ).pop(image != null ? File(image.path) : null);
              },
              child: const Text('從相簿選擇'),
            ),
            TextButton(
              onPressed: () async {
                final image = await picker.pickImage(
                  source: ImageSource.camera,
                );
                Navigator.of(
                  context,
                ).pop(image != null ? File(image.path) : null);
              },
              child: const Text('拍照'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(null); // 取消選擇
              },
              child: const Text('取消'),
            ),
          ],
        );
      },
    );
    if (pickedFile != null) {
      setState(() {
        _images[index] = pickedFile; // 存儲選擇的圖片
      });
      await _uploadImage(pickedFile, index); // 開始上傳圖片
    }
  }

  Future<void> _uploadImage(File imageFile, int index) async {
    setState(() {
      _isUploading[index] = true; // 開始上傳
      _uploadProgress[index] = 0.0; // 重置進度
    });
    // 模擬上傳過程
    for (int i = 0; i <= 100; i += 10) {
      await Future.delayed(Duration(milliseconds: 200)); // 模擬延遲
      setState(() {
        _uploadProgress[index] = i / 100; // 更新進度
      });
    }
    // 上傳完成
    setState(() {
      _isUploading[index] = false; // 結束上傳
    });
  }

  Future<void> _recordVideoAndReturnFile() async {
    // 顯示提醒對話框
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("身份辨識", textAlign: TextAlign.center),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Divider(color: Colors.grey, thickness: 1), // 分隔線
              const SizedBox(height: 10),
              Image.asset("assets/04_APP_個人資料/身份辨識/sample_pic.png"),
              const SizedBox(height: 10),
              Row(
                children: [
                  Image.asset("assets/04_APP_個人資料/身份辨識/icon_hat.png"),
                  const SizedBox(width: 5),
                  const Text("請脫下帽子"),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Image.asset("assets/04_APP_個人資料/身份辨識/icon_Glasses.png"),
                  const SizedBox(width: 5),
                  const Text("請脫下眼鏡"),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Image.asset("assets/04_APP_個人資料/身份辨識/icon_facemask.png"),
                  const SizedBox(width: 5),
                  const Text("請脫下口罩"),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Image.asset("assets/04_APP_個人資料/身份辨識/icon_face.png"),
                  const SizedBox(width: 5),
                  const Text("頭髮不要遮到眼睛"),
                ],
              ),
            ],
          ),
          actions: [
            ButtonStyle01(
              title: '我知道了',
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        );
      },
    );
    // 若使用者取消或未確認，則不進行錄影
    if (confirm != true) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('取消錄影')));
      return;
    }
    try {
      // 開始錄影流程
      final File? videoFile = await Navigator.push<File?>(
        context,
        MaterialPageRoute(builder: (_) => RecordScreen()),
      );
      if (videoFile != null) {
        setState(() {
          _confirmedVideoFile = videoFile;
          _videoController?.dispose();
          _videoController = VideoPlayerController.file(videoFile)
            ..initialize().then((_) {
              setState(() {});
              _videoController!.play();
            });
        });
      }
    } catch (e) {
      print("錄影流程發生錯誤：$e");
    }
  }

  Future<void> uptUserDetail() async {
    if (context.read<AuthProvider>().isDemoSession) return;
    if (_formKey.currentState!.validate()) {
      // 收集需要更新的資料
      final updatedData = {
        'sHomePhone': _userData!['sHomePhone'],
        'sAddress': _userData!['sAddress'],
        'sLiveAddress': _userData!['sLiveAddress'],
        'sContactName': _userData!['sContactName'],
        'sContactPhone': _userData!['sContactPhone'],
        'sWorkInfo': _userData!['sWorkInfo'],
        'sCompanyName': _userData!['sCompanyName'],
        'sCompanyPhone': _userData!['sCompanyPhone'],
        'sCompanyAddress': _userData!['sCompanyAddress'],
        'sMoneyYear': _userData!['sMoneyYear'],
        'sJobTitle': _userData!['sJobTitle'],
        'sEducation': _userData!['sEducation'],
        'sMarriage': _userData!['sMarriage'],
        'nExpectLoan': _userData!['nExpectLoan'],
        'sBankCode': _userBankData!['sBankCode'],
        'sBankNumber': _userBankData!['sBankNumber'],
        'sBankBranches': _userBankData!['sBankBranches'],
      };
      // 開始 loading
      setState(() {
        _isLoading = true;
      });
      try {
        final uptUserDetailService = UptUserDetailService();
        final success = await uptUserDetailService.uptUserDetail(
          _token!,
          updatedData['sHomePhone'],
          updatedData['sAddress'],
          updatedData['sLiveAddress'],
          updatedData['sContactName'],
          updatedData['sContactPhone'],
          updatedData['sWorkInfo'],
          updatedData['sCompanyName'],
          updatedData['sCompanyPhone'],
          updatedData['sCompanyAddress'],
          updatedData['sMoneyYear'],
          updatedData['sJobTitle'],
          updatedData['sEducation'],
          updatedData['sMarriage'],
          updatedData['nExpectLoan'],
          updatedData['sBankCode'],
          updatedData['sBankNumber'],
          updatedData['sBankBranches'],
          _images[0]!, // 上傳圖片
          _images[1]!,
          _images[2]!,
          _images[3]!,
          _images[4]!,
          _images[5]!,
          _confirmedVideoFile!,
        );
        // 檢查回傳是否有錯誤
        if (success) {
          print('個人資料送出成功!');
          // 清除 token
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('個人資料送出成功')));
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => PersonalPage()),
          );
        } else {
          print('個人資料送出錯誤!');
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('個人資料送出錯誤')));
        }
      } catch (e) {
        print('個人資料送出失敗!');
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('個人資料送出失敗')));
      } finally {
        // 結束 loading
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        _token = authProvider.token;
        _account = authProvider.account;
        _qrName = authProvider.qrName;
        _qrLink = authProvider.qrLink; // 獲取最新的 QR 連結
        _serviceLink = authProvider.serviceLink;
        _qrImg = authProvider.qrImg;
        _loanReady = authProvider.loanReady;

        return Scaffold(
          resizeToAvoidBottomInset: true,
          body: Stack(
            children: [
              SingleChildScrollView(
                child: Container(
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/00_APP_註冊登入/top_bg.png'),
                      fit: BoxFit.contain,
                      alignment: Alignment.topCenter,
                    ),
                  ),
                  padding: EdgeInsets.all(screenWidth * 0.05),
                  child: Column(
                    children: [
                      QrHeaderWidget(
                        screenWidth: screenWidth,
                        qrName: _qrName,
                        qrImg: _qrImg,
                      ),
                      if (authProvider.isDemoSession)
                        _buildDemoProfile(screenWidth)
                      else ...[
                        UserDataFormFieldsWidget(
                          userData: _userData,
                          userBankData: _userBankData,
                          formKey: _formKey,
                          loanReady: _loanReady,
                          onChanged: (key, value) {
                            setState(() {
                              _userData![key] = value;
                              _userBankData![key] = value;
                            });
                          },
                        ),
                        if (_loanReady != 'ready') ...[
                          UploadImageWidget(
                            images: _images,
                            isUploading: _isUploading,
                            uploadProgress: _uploadProgress,
                            onPickImage: _pickImage,
                          ),
                          UploadVideoWidget(
                            confirmedVideoFile: _confirmedVideoFile,
                            videoController: _videoController,
                            onRecordVideo: _recordVideoAndReturnFile,
                          ),
                          if (_isLoading)
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: screenWidth * 0.12,
                                  height: screenWidth * 0.12,
                                  child: const CircularProgressIndicator(),
                                ),
                                SizedBox(height: screenWidth * 0.04),
                                Text(
                                  '資料傳送中，請勿離開頁面',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                    fontSize: screenWidth * 0.045,
                                  ),
                                ),
                              ],
                            )
                          else
                            ElevatedButton(
                              onPressed: uptUserDetail,
                              child: const Text('送出資料'),
                            ),
                        ],
                      ],
                      ButtonStyle02(
                        title: '免費諮詢',
                        onPressed: () {
                          _serviceLink != null && _serviceLink!.isNotEmpty
                              ? launchUrl(Uri.parse(_serviceLink!))
                              : ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('服務連結無效或未設定')),
                              );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          floatingActionButton: CustomFloatingActionButton(
            qrLink: _qrLink,
          ), // 使用自定義的浮動按鈕

          bottomNavigationBar: CustomBottomNavigationBar(currentIndex: 3),
        );
      },
    );
  }

  Widget _buildDemoProfile(double screenWidth) {
    final profile = _demoProfile;
    if (profile == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Card(
      child: Padding(
        padding: EdgeInsets.all(screenWidth * 0.04),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '本機示範個人資料',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('以下均為合成資料，僅供展示；不會連線或上傳。'),
            _demoProfileField('姓名', profile.realName),
            _demoProfileField('電話', profile.phone),
            _demoProfileField('身分證字號', profile.idCard),
            _demoProfileField('地址', profile.address),
            _demoProfileField('公司', profile.companyName),
            _demoProfileField('職位', profile.jobTitle),
            _demoProfileField('銀行代碼', profile.bankDetails.bankCode),
            _demoProfileField('銀行帳號', profile.bankDetails.accountNumber),
          ],
        ),
      ),
    );
  }

  Widget _demoProfileField(String label, String value) => ListTile(
    contentPadding: EdgeInsets.zero,
    dense: true,
    title: Text(label),
    subtitle: Text(value),
  );
}
