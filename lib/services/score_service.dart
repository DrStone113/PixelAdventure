import 'package:pocketbase/pocketbase.dart';
import 'package:ct312h_project/services/user_manager.dart';

class ScoreService {
  static final pb = PocketBase('http://10.0.2.2:8090');

  // 1. Lưu điểm lên Server
  static Future<void> saveScore(int score) async {
    try {
      final userId = await UserManager.getUserId();
      final userName = await UserManager.getUserName();

      // Gửi dữ liệu lên collection 'scores'
      await pb
          .collection('scores')
          .create(
            body: {'user_id': userId, 'user_name': userName, 'score': score},
          );
      // ignore: avoid_print
      print("Đã lưu điểm thành công cho $userName");
    } catch (e) {
      // ignore: avoid_print
      print("Lỗi lưu điểm: $e");
    }
  }

  // 2. Lấy lịch sử đấu của riêng tôi
  static Future<List<RecordModel>> getMyHistory() async {
    try {
      final userId = await UserManager.getUserId();

      // Lấy danh sách, lọc theo user_id, sắp xếp mới nhất lên đầu
      final result = await pb
          .collection('scores')
          .getList(
            filter: 'user_id = "$userId"',
            sort: '-created', // Dấu trừ nghĩa là giảm dần (mới nhất trước)
          );

      return result.items;
    } catch (e) {
      // ignore: avoid_print
      print("Lỗi lấy lịch sử: $e");
      return [];
    }
  }

  static Future<List<RecordModel>> getTopScores() async {
    try {
      // Lấy 10 dòng, sắp xếp theo cột 'score' giảm dần (dấu trừ -score)
      final result = await pb
          .collection('scores')
          .getList(page: 1, perPage: 10, sort: '-score');

      return result.items;
    } catch (e) {
      // ignore: avoid_print
      print("Lỗi lấy bảng xếp hạng: $e");
      return [];
    }
  }
}
