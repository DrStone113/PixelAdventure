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

  @override
  Widget build(BuildContext context) {
    // Responsive layout
    final size = MediaQuery.of(context).size;
    final isLandscape = size.width > size.height;
    final maxWidth = isLandscape ? size.width * 0.6 : size.width * 0.9;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          maxHeight: size.height * 0.85,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF2D5016), // Dark green
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFFE66D), width: 4), // Yellow border
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFF3D6B1F), // Medium green
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
                border: Border(
                  bottom: BorderSide(color: Color(0xFFFFE66D), width: 2),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'ACHIEVEMENTS',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFFFE66D), // Yellow text
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () {
                          widget.game.overlays.remove('Achievements');
                          widget.game.overlays.add('MainMenu');
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Progress bar
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$_unlockedCount / ${_achievements.length} Unlocked',
                            style: const TextStyle(
                              color: Color(0xFFD4E89E),
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                    ],
                  ),
                ],
              ),
            ),

            // Achievements list
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: Colors.amber),
                    )
                  : _achievements.isEmpty
                      ? const Center(
                          child: Text(
                            'No achievements yet',
                            style: TextStyle(color: Colors.white54),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _achievements.length,
                          itemBuilder: (context, index) {
                            return _buildAchievementCard(
                              _achievements[index],
                              index,
                            );
                          },
                        ),
            ),

            // Footer
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFF3D6B1F),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
              ),
              child: Center(
                child: PixelButton(
                  imagePath: 'assets/images/Menu/Buttons/Back.png',
                  size: 64,
                  onPressed: () {
                    widget.game.overlays.remove('Achievements');
                    widget.game.overlays.add('MainMenu');
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAchievementCard(Map<String, dynamic> achievement, int index) {
    final isUnlocked = achievement['unlocked'] == 1;
    final name = achievement['name'] ?? 'Unknown';
    final description = achievement['description'] ?? '';
    final unlockedAt = achievement['unlocked_at'];

    // Achievement icons
    final icons = [
      Icons.flag,
      Icons.apple,
      Icons.speed,
      Icons.favorite,
      Icons.sports_gymnastics,
      Icons.star,
    ];
    final icon = index < icons.length ? icons[index] : Icons.emoji_events;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 12),
      child: Card(
        color: isUnlocked
            ? Colors.amber.withOpacity(0.2)
            : Colors.white.withOpacity(0.05),
        elevation: isUnlocked ? 8 : 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isUnlocked ? Colors.amber : Colors.white.withOpacity(0.1),
            width: isUnlocked ? 2 : 1,
          ),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          leading: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: isUnlocked
                  ? Colors.amber.withOpacity(0.3)
                  : Colors.grey.withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(
                color: isUnlocked ? Colors.amber : Colors.grey,
                width: 2,
              ),
            ),
            child: Icon(
              icon,
              color: isUnlocked ? Colors.amber : Colors.grey,
              size: 28,
            ),
          ),
          title: Text(
            name,
            style: TextStyle(
              color: isUnlocked ? Colors.white : Colors.grey,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  color: isUnlocked ? Colors.white70 : Colors.grey[600],
                  fontSize: 13,
                ),
              ),
              if (isUnlocked && unlockedAt != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.access_time,
                      size: 12,
                      color: Colors.amber,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Unlocked: ${_formatDate(unlockedAt)}',
                      style: const TextStyle(
                        color: Colors.amber,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
          trailing: isUnlocked
              ? Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.amber,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 20,
                  ),
                )
              : Icon(
                  Icons.lock,
                  color: Colors.grey[600],
                  size: 24,
                ),
        ),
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
