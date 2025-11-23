import 'package:ct312h_project/pixel_adventure.dart';
import 'package:ct312h_project/services/database_service.dart';
import 'package:ct312h_project/components/pixel_button.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AchievementsScreen extends StatefulWidget {
  final PixelAdventure game;

  const AchievementsScreen({super.key, required this.game});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  List<Map<String, dynamic>> _achievements = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAchievements();
  }

  Future<void> _loadAchievements() async {
    final achievements = await DatabaseService.getAchievements();
    setState(() {
      _achievements = achievements;
      _isLoading = false;
    });
  }

  int get _unlockedCount =>
      _achievements.where((a) => a['unlocked'] == 1).length;

  double get _progressPercentage =>
      _achievements.isEmpty ? 0 : (_unlockedCount / _achievements.length) * 100;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.black26,
        body: Center(
          child: Container(
            width: size.width * 0.92,
            height: size.height * 0.9,
            constraints: const BoxConstraints(
              maxWidth: 950,
              maxHeight: 800,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF2D5016),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFFE66D), width: 4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.5),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              children: [
                // Header with Back button on top left
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Color(0xFF3D6B1F),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(8),
                      topRight: Radius.circular(8),
                    ),
                    border: Border(
                      bottom: BorderSide(color: Color(0xFFFFE66D), width: 2),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Title row with back button
                      Row(
                        children: [
                          PixelButton(
                            imagePath: 'assets/images/Menu/Buttons/Back.png',
                            size: 32,
                            onPressed: () {
                              widget.game.overlays.remove('Achievements');
                              // MainMenu vẫn ở phía sau, không cần add lại
                            },
                          ),
                          const Expanded(
                            child: Text(
                              'ACHIEVEMENTS',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFFFE66D),
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                          const SizedBox(width: 32),
                        ],
                      ),
                      
                      const SizedBox(height: 8),
                      
                      // Progress section
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2D5016),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFB8D978), width: 2),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Progress: $_unlockedCount / ${_achievements.length}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '${_progressPercentage.toStringAsFixed(0)}%',
                                  style: const TextStyle(
                                    color: Color(0xFFFFE66D),
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: _progressPercentage / 100,
                                minHeight: 16,
                                backgroundColor: const Color(0xFF1A3010),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  _progressPercentage == 100
                                      ? const Color(0xFFFFD700)
                                      : const Color(0xFF4CAF50),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Achievements grid
                Expanded(
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFFFFE66D),
                          ),
                        )
                      : _achievements.isEmpty
                          ? const Center(
                              child: Text(
                                'No achievements yet',
                                style: TextStyle(
                                  color: Colors.white54,
                                  fontSize: 16,
                                ),
                              ),
                            )
                          : GridView.builder(
                              padding: const EdgeInsets.all(12),
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: size.width > 600 ? 2 : 1,
                                childAspectRatio: 4.5,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 8,
                              ),
                              itemCount: _achievements.length,
                              itemBuilder: (context, index) {
                                return _buildAchievementCard(
                                  _achievements[index],
                                  index,
                                );
                              },
                            ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAchievementCard(Map<String, dynamic> achievement, int index) {
    final isUnlocked = achievement['unlocked'] == 1;
    final name = achievement['name'] ?? 'Unknown';
    final description = achievement['description'] ?? '';
    final unlockedAt = achievement['unlocked_at'];

    final icons = [
      Icons.flag,
      Icons.apple,
      Icons.speed,
      Icons.favorite,
      Icons.sports_gymnastics,
      Icons.star,
    ];
    final icon = index < icons.length ? icons[index] : Icons.emoji_events;

    final colors = [
      const Color(0xFF4CAF50),
      const Color(0xFFF44336),
      const Color(0xFF2196F3),
      const Color(0xFFE91E63),
      const Color(0xFF9C27B0),
      const Color(0xFFFFC107),
    ];
    final iconColor = index < colors.length ? colors[index] : const Color(0xFFFFE66D);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isUnlocked
            ? const Color(0xFF3D6B1F)
            : const Color(0xFF1A3010),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isUnlocked ? iconColor : const Color(0xFF2D5016),
          width: 2,
        ),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isUnlocked
                  ? iconColor.withValues(alpha: 0.2)
                  : Colors.grey.withValues(alpha: 0.1),
              shape: BoxShape.circle,
              border: Border.all(
                color: isUnlocked ? iconColor : Colors.grey,
                width: 2,
              ),
            ),
            child: Icon(
              icon,
              color: isUnlocked ? iconColor : Colors.grey,
              size: 22,
            ),
          ),
          
          const SizedBox(width: 10),
          
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: isUnlocked ? Colors.white : Colors.grey,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: TextStyle(
                    color: isUnlocked
                        ? const Color(0xFFD4E89E)
                        : Colors.grey.shade700,
                    fontSize: 10,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (isUnlocked && unlockedAt != null) ...[
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 9,
                        color: iconColor,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        _formatDate(unlockedAt),
                        style: TextStyle(
                          color: iconColor,
                          fontSize: 8,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          
          // Status icon
          Icon(
            isUnlocked ? Icons.check_circle : Icons.lock,
            color: isUnlocked ? iconColor : Colors.grey,
            size: 20,
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MMM dd, yyyy').format(date);
    } catch (e) {
      return '';
    }
  }
}
