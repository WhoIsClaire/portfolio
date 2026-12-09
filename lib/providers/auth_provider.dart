import 'package:flutter/material.dart';

class AuthProvider with ChangeNotifier {
  String? _token;
  String? _account;
  String? _qrName;
  String? _qrLink;
  String? _serviceLink;
  String? _qrImg;
  int? _hasVideo;
  String? _loanReady;
  String? _companyName;
  String? get token => _token;
  String? get account => _account;
  String? get qrName => _qrName;
  String? get qrLink => _qrLink;
  String? get serviceLink => _serviceLink;
  String? get qrImg => _qrImg;
  int? get hasVideo => _hasVideo;
  String? get loanReady => _loanReady;
  String? get companyName => _companyName;
  // 參數可以為 null
  void setToken(String? token) {
    _token = token;
    notifyListeners(); // 通知所有監聽者更新
  }

  // 參數可以為 null
  void setAccount(String? account) {
    _account = account;
    notifyListeners(); // 通知所有監聽者更新
  }

  void setQrName(String? qrName) {
    _qrName = qrName;
    notifyListeners();
  }

  void setQrLink(String? qrLink) {
    _qrLink = qrLink;
    notifyListeners();
  }

  void setServiceLink(String? serviceLink) {
    _serviceLink = serviceLink;
    notifyListeners();
  }

  void setQrImg(String? qrImg) {
    _qrImg = qrImg;
    notifyListeners();
  }

  void setHasVideo(int? hasVideo) {
    _hasVideo = hasVideo;
    notifyListeners();
  }

  void setLoanReady(String? loanReady) {
    _loanReady = loanReady;
    notifyListeners();
  }

  void setCompanyName(String? companyName) {
    _companyName = companyName;
    notifyListeners();
  }
}
