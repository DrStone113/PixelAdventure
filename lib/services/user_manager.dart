import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'dart:math';

class UserManager {
  static String? _userId;
  static String? _userName;

  // Lấy ID (Nếu chưa có thì tạo mới và lưu vào máy)
  static Future<String> getUserId() async {
    if (_userId != null) return _userId!;
    final prefs = await SharedPreferences.getInstance();
    _userId = prefs.getString('my_user_id');

    if (_userId == null) {
      _userId = const Uuid().v4(); // Tạo mã ngẫu nhiên duy nhất
      await prefs.setString('my_user_id', _userId!);
    }
    return _userId!;
  }

  // Lấy Tên (Nếu chưa có thì tự sinh tên ngẫu nhiên)
  static Future<String> getUserName() async {
    if (_userName != null) return _userName!;
    final prefs = await SharedPreferences.getInstance();
    _userName = prefs.getString('my_user_name');

    if (_userName == null) {
      _userName = _generateRandomName();
      await prefs.setString('my_user_name', _userName!);
    }
    return _userName!;
  }

  // Hàm sinh tên vui nhộn
  static String _generateRandomName() {
    List<String> adjs = ['Super', 'Pink', 'Angry', 'Fast', 'Happy'];
    List<String> chars = ['Ninja', 'Frog', 'Dude', 'Mask', 'Hero'];
    var r = Random();
    return '${adjs[r.nextInt(adjs.length)]} ${chars[r.nextInt(chars.length)]} #${r.nextInt(999)}';
  }
}
