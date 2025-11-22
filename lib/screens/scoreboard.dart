import 'package:ct312h_project/pixel_adventure.dart';
import 'package:ct312h_project/services/score_service.dart';
import 'package:flutter/material.dart';
import 'package:pocketbase/pocketbase.dart';

class Scoreboard extends StatelessWidget {
  final PixelAdventure game;

  const Scoreboard({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF211F30), // Màu nền game
      body: SafeArea(
        child: Column(
          children: [
            // 1. TIÊU ĐỀ
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'LEADERBOARD',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 2,
                  fontFamily: 'Pixel',
                ),
              ),
            ),

            // 2. DANH SÁCH ĐIỂM (Load từ PocketBase)
            Expanded(
              child: FutureBuilder<List<RecordModel>>(
                future: ScoreService.getTopScores(),
                builder: (context, snapshot) {
                  // Đang tải...
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  // Có lỗi...
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        "Error: ${snapshot.error}",
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  }

                  final scores = snapshot.data ?? [];

                  // Danh sách trống...
                  if (scores.isEmpty) {
                    return const Center(
                      child: Text(
                        "No scores yet!",
                        style: TextStyle(color: Colors.white),
                      ),
                    );
                  }

                  // Hiển thị danh sách
                  return ListView.builder(
                    itemCount: scores.length,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemBuilder: (context, index) {
                      final item = scores[index];
                      final name = item.data['user_name'] ?? 'Unknown';
                      final score = item.data['score'] ?? 0;

                      // Màu sắc riêng cho Top 1, 2, 3
                      Color rankColor = Colors.white;
                      if (index == 0) rankColor = Colors.yellow; // Vàng
                      if (index == 1) rankColor = Colors.grey; // Bạc
                      if (index == 2) rankColor = Colors.brown; // Đồng

                      return Card(
                        color: Colors.white.withOpacity(0.1),
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: rankColor,
                            foregroundColor: Colors.black,
                            child: Text(
                              "#${index + 1}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            name.toString(),
                            style: TextStyle(
                              color: rankColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          trailing: Text(
                            "$score",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            // 3. NÚT QUAY LẠI MENU
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: 200,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    // Ẩn bảng xếp hạng -> Menu sẽ tự hiện ra (vì Menu nằm dưới)
                    // Hoặc xóa Scoreboard và add MainMenu
                    game.overlays.remove('Scoreboard');
                    game.overlays.add('MainMenu');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                  ),
                  child: const Text(
                    'BACK TO MENU',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
