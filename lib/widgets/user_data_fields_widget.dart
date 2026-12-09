import 'package:flutter/material.dart';

class UserDataFormFieldsWidget extends StatelessWidget {
  final Map<String, dynamic>? userData; // 傳入的用戶資料
  final Map<String, dynamic>? userBankData; // 傳入的用戶資料
  final GlobalKey<FormState> formKey;
  final String? loanReady; // 貸款準備狀態

  const UserDataFormFieldsWidget({
    super.key,
    required this.userData,
    required this.userBankData,
    required this.formKey,
    required this.loanReady,
    required Null Function(dynamic key, dynamic value) onChanged,
    // Map<String, dynamic>? userBankData,
  });
  @override
  Widget build(BuildContext context) {
    // 如果 userData 為 null，顯示進度指示器
    if (userData == null && userBankData == null) {
      return const CircularProgressIndicator();
    }
    // 從 userData 中提取詳細資料
    final aDetail = userData;
    final aBank = userBankData;

    // 如果 aDetail 為 null，顯示錯誤訊息
    if (aDetail == null && aBank == null) {
      return const Text('個人資料無法顯示');
    }
    return Form(
      key: formKey,
      child: Column(
        children: [
          _buildReadOnlyField('姓名', aDetail!['sRealName']),
          _buildReadOnlyField('電話', aDetail['sPhone']),
          _buildMaskedIdField('身份證字號', aDetail['sIdCard']),

          if (loanReady != 'ready') ...[
            // _buildReadOnlyField('貸款準備狀態', '已準備'),
            _buildTextField('戶籍地址', aDetail['sAddress'], 'sAddress'),
            _buildTextField('目前居住地址', aDetail['sLiveAddress'], 'sLiveAddress'),
            // _buildTextField('聯絡人姓名', aDetail!['sContactName'], 'sContactName'),
            // _buildTextField('聯絡人電話', aDetail!['sContactPhone'], 'sContactPhone'),
            // _buildTextField('工作資料', aDetail!['sWorkInfo'], 'sWorkInfo'),
            _buildTextField('公司名稱', aDetail['sCompanyName'], 'sCompanyName'),
            _buildTextField('公司電話', aDetail['sCompanyPhone'], 'sCompanyPhone'),
            _buildTextField(
              '公司地址',
              aDetail['sCompanyAddress'],
              'sCompanyAddress',
            ),
            _buildTextField('年資', aDetail['sMoneyYear'], 'sMoneyYear'),
            _buildTextField('職位名稱', aDetail['sJobTitle'], 'sJobTitle'),
            _buildTextField('教育程度', aDetail['sEducation'], 'sEducation'),
            _buildTextField('婚姻狀況', aDetail['sMarriage'], 'sMarriage'),
            _buildTextField('期望貸款金額', aDetail['nExpectLoan'], 'nExpectLoan'),
            _buildTextField('收款帳戶', aBank!['sBankCode'], 'sBankCode'),
            _buildTextField('銀行代碼', aBank['sBankNumber'], 'sBankNumber'),
            _buildTextField('開戶行', aBank['sBankBranches'], 'sBankBranches'),
          ] else ...[
            Align(
              alignment: Alignment.center,
              child: Text(
                "已提交個人資料，若要修改請與客服聯繫",
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ],
        // SizedBox(hight: screenWidth * 0.02),        ],
      ),
    );
  }

  // 建立只讀欄位
  Widget _buildReadOnlyField(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: TextFormField(
        initialValue: value ?? 'N/A',
        readOnly: true, // 設為只讀
        enabled: false, // 禁用編輯
        decoration: InputDecoration(
          labelText: label,
          fillColor: Colors.grey[50],
          filled: true,
          border: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black),
          ),
        ),
      ),
    );
  }

  // 建立可編輯欄位
  Widget _buildTextField(String label, String initialValue, String fieldKey) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: TextFormField(
        initialValue: initialValue, // 設定初始值為傳入的資料
        decoration: InputDecoration(
          labelText: label,
          errorStyle: const TextStyle(color: Colors.red),
          border: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.grey),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.blue),
          ),
          errorBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.red),
          ),
        ),
        onChanged: (value) {
          // 當用戶修改欄位時更新 userData
          userData![fieldKey] = value; // 更新 userData 中的對應欄位
          userBankData![fieldKey] = value; // 更新 userBankData 中的對應欄位
        },
        validator: (value) {
          // 驗證欄位是否為空
          if (value == null || value.isEmpty) {
            return '欄位不得為空';
          }
          return null; // 驗證通過
        },
      ),
    );
  }
}

// 建立遮蔽身分證欄位
Widget _buildMaskedIdField(String label, String? value) {
  String masked = '';
  if (value != null && value.length >= 4) {
    final first2 = value.substring(0, 2);
    final last2 = value.substring(value.length - 2);
    masked = '$first2${'*' * (value.length - 4)}$last2';
  } else if (value != null) {
    masked = value; // 長度不足4就不遮蔽
  } else {
    masked = 'N/A';
  }
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: TextFormField(
      initialValue: masked,
      readOnly: true,
      enabled: false,
      decoration: InputDecoration(
        labelText: label,
        fillColor: Colors.grey[50],
        filled: true,
        border: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.black),
        ),
      ),
    ),
  );
}
