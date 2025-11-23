import 'package:ct312h_project/pixel_adventure.dart';
import 'package:ct312h_project/services/database_service.dart';
import 'package:ct312h_project/services/user_manager.dart';
import 'package:ct312h_project/components/pixel_button.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  final PixelAdventure game;

  const ProfileScreen({super.key, required this.game});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _userName = '';
  List<Map<String, dynamic>> _recentScores = [];
  List<Map<String, dynamic>> _achievements = [];
  int _totalGamesPlayed = 0;
  int _highestScore = 0;
  int _totalScore = 0;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    // Load user id and name
    final userId = await UserManager.getUserId();
    final name = await UserManager.getUserName();

    // Load recent scores by user_id
    final scores = await DatabaseService.getUserHistory(userId);

    // Load achievements
    final achievements = await DatabaseService.getAchievements();

    // Calculate statistics
    int totalGames = scores.length;
    int highest = 0;
    int total = 0;

    for (var score in scores) {
      int points = score['score'] as int;
      if (points > highest) highest = points;
      total += points;
    }

    setState(() {
      _userName = name;
      _recentScores = scores.take(10).toList();
      _achievements = achievements;
      _totalGamesPlayed = totalGames;
      _highestScore = highest;
      _totalScore = total;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Responsive layout
    final size = MediaQuery.of(context).size;
    final isLandscape = size.width > size.height;
    final crossAxisCount = isLandscape ? 4 : 2;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
      backgroundColor: const Color(0xFF211F30),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // App Bar
            SliverAppBar(
              backgroundColor: const Color(0xFF211F30),
              pinned: true,
              expandedHeight: 120,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  _userName,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                centerTitle: true,
              ),
              leading: Padding(
                padding: const EdgeInsets.all(8.0),
                child: PixelButton(
                  imagePath: 'assets/images/Menu/Buttons/Back.png',
                  size: 40,
                  onPressed: () {
                    context.pop();
                  },
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.white),
                  onPressed: _showEditNameDialog,
                ),
              ],
            ),

            // Statistics Cards
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.5,
                ),
                delegate: SliverChildListDelegate([
                  _buildStatCard(
                    icon: Icons.sports_esports,
                    label: 'Games Played',
                    value: _totalGamesPlayed.toString(),
                    color: Colors.blue,
                  ),
                  _buildStatCard(
                    icon: Icons.star,
                    label: 'Highest Score',
                    value: _highestScore.toString(),
                    color: Colors.amber,
                  ),
                  _buildStatCard(
                    icon: Icons.trending_up,
                    label: 'Total Score',
                    value: _totalScore.toString(),
                    color: Colors.green,
                  ),
                  _buildStatCard(
                    icon: Icons.emoji_events,
                    label: 'Achievements',
                    value: '${_achievements.where((a) => a['unlocked'] == 1).length}/${_achievements.length}',
                    color: Colors.purple,
                  ),
                ]),
              ),
            ),

            // Achievements Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ACHIEVEMENTS',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._achievements.map((achievement) {
                      final isUnlocked = achievement['unlocked'] == 1;
                      return Card(
                        color: isUnlocked
                            ? Colors.amber.withValues(alpha: 0.2)
                            : Colors.white.withValues(alpha: 0.05),
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: Icon(
                            isUnlocked ? Icons.check_circle : Icons.lock,
                            color: isUnlocked ? Colors.amber : Colors.grey,
                            size: 32,
                          ),
                          title: Text(
                            achievement['name'],
                            style: TextStyle(
                              color: isUnlocked ? Colors.white : Colors.grey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            achievement['description'],
                            style: TextStyle(
                              color: isUnlocked ? Colors.white70 : Colors.grey,
                            ),
                          ),
                          trailing: isUnlocked && achievement['unlocked_at'] != null
                              ? Text(
                                  _formatDate(achievement['unlocked_at']),
                                  style: const TextStyle(
                                    color: Colors.white54,
                                    fontSize: 12,
                                  ),
                                )
                              : null,
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),

            // Recent Scores Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'RECENT GAMES',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_recentScores.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Text(
                            'No games played yet',
                            style: TextStyle(color: Colors.white54),
                          ),
                        ),
                      )
                    else
                      ..._recentScores.asMap().entries.map((entry) {
                        final index = entry.key;
                        final score = entry.value;
                        return Card(
                          color: Colors.white.withValues(alpha: 0.05),
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: _getScoreColor(score['score']),
                              child: Text(
                                '#${index + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(
                              score['level_name'] ?? 'Unknown Level',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              _formatDate(score['created_at']),
                              style: const TextStyle(color: Colors.white54),
                            ),
                            trailing: Text(
                              '${score['score']} pts',
                              style: const TextStyle(
                                color: Colors.amber,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),

            // Bottom padding
            const SliverToBoxAdapter(
              child: SizedBox(height: 80),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Card(
      color: color.withValues(alpha: 0.2),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getScoreColor(int score) {
    if (score >= 100) return Colors.amber;
    if (score >= 50) return Colors.blue;
    return Colors.grey;
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MMM dd, yyyy').format(date);
    } catch (e) {
      return '';
    }
  }

  void _showEditNameDialog() {
    final TextEditingController controller = TextEditingController(text: _userName);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2D5016),
        title: const Text(
          'Edit Player Name',
          style: TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Enter new name',
            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Color(0xFFFFE66D)),
            ),
          ),
          maxLength: 20,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          TextButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isNotEmpty && newName != _userName) {
                // Save context before async operations
                final navigator = Navigator.of(context);
                final messenger = ScaffoldMessenger.of(context);
                
                // Save to SharedPreferences
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString('my_user_name', newName);
                
                // Update UI
                setState(() {
                  _userName = newName;
                });
                
                // Check if widget is still mounted before using context
                if (!mounted) return;
                
                navigator.pop();
                
                // Show success message
                messenger.showSnackBar(
                  SnackBar(
                    content: Text('Name updated to: $newName'),
                    backgroundColor: const Color(0xFF5A8A2F),
                  ),
                );
              }
            },
            child: const Text('Save', style: TextStyle(color: Color(0xFFFFE66D))),
          ),
        ],
      ),
    );
  }
}
