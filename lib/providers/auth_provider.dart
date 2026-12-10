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
  bool _isDemoSession = false;
  String? get token => _token;
  String? get account => _account;
  String? get qrName => _qrName;
  String? get qrLink => _qrLink;
  String? get serviceLink => _serviceLink;
  String? get qrImg => _qrImg;
  int? get hasVideo => _hasVideo;
  String? get loanReady => _loanReady;
  String? get companyName => _companyName;
  bool get isDemoSession => _isDemoSession;

  void setDemoSession(bool isDemoSession) {
    _isDemoSession = isDemoSession;
    notifyListeners();
  }

  void clearSession() {
    _token = null;
    _account = null;
    _qrName = null;
    _qrLink = null;
    _serviceLink = null;
    _qrImg = null;
    _hasVideo = null;
    _loanReady = null;
    _isDemoSession = false;
    notifyListeners();
  }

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
