import 'package:ct312h_project/pixel_adventure.dart';
import 'package:ct312h_project/services/database_service.dart';
import 'package:ct312h_project/services/notification_service.dart';
import 'package:ct312h_project/components/pixel_button.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SettingsScreen extends StatefulWidget {
  final PixelAdventure game;

  const SettingsScreen({super.key, required this.game});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _playSounds = true;
  double _soundVolume = 1.0;
  bool _showControls = true;
  bool _dailyReminder = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final soundsStr = await DatabaseService.getSetting('playSounds');
    final volumeStr = await DatabaseService.getSetting('soundVolume');
    final controlsStr = await DatabaseService.getSetting('showMobileControls');
    final reminderStr = await DatabaseService.getSetting('dailyReminder');

    setState(() {
      _playSounds = soundsStr == '1' || soundsStr == null;
      _soundVolume = double.tryParse(volumeStr ?? '1.0') ?? 1.0;
      _showControls = controlsStr == '1' || controlsStr == null;
      _dailyReminder = reminderStr == '1';
    });

    widget.game.playSounds = _playSounds;
    widget.game.soundVolume = _soundVolume;
    widget.game.showMobileControls = _showControls;
  }

  Future<void> _saveSetting(String key, String value) async {
    await DatabaseService.saveSetting(key, value);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.black26,
        body: Center(
          child: Container(
            width: size.width * 0.9,
            height: size.height * 0.65,
            constraints: const BoxConstraints(
              maxWidth: 900,
              maxHeight: 500,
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
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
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
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.settings, color: Color(0xFFFFE66D), size: 22),
                      SizedBox(width: 8),
                      Text(
                        'SETTINGS',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFFFE66D),
                          letterSpacing: 2,
                        ),
                      ),
                      Icon(Icons.settings, color: Color(0xFFFFE66D), size: 22),
                    ],
                  ),
                ),

              // Content - 3 column layout
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Left column - Sound & Volume
                      Expanded(
                        child: Column(
                          children: [
                            Expanded(
                              child: _buildSettingCard(
                                icon: Icons.volume_up,
                                iconColor: const Color(0xFF4CAF50),
                                title: 'Sound',
                                value: _playSounds ? 'ON' : 'OFF',
                                control: Switch(
                                  value: _playSounds,
                                  activeTrackColor: const Color(0xFF81C784),
                                  activeThumbColor: const Color(0xFF4CAF50),
                                  onChanged: (value) {
                                    setState(() => _playSounds = value);
                                    widget.game.playSounds = value;
                                    _saveSetting('playSounds', value ? '1' : '0');
                                    
                                    // Play/stop music based on setting
                                    if (value) {
                                      widget.game.playMenuMusic();
                                    } else {
                                      widget.game.stopAllMusic();
                                    }
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Expanded(
                              child: _buildSettingCard(
                                icon: Icons.volume_down,
                                iconColor: const Color(0xFFFF9800),
                                title: 'Volume',
                                value: '${(_soundVolume * 100).toInt()}%',
                                control: Slider(
                                  value: _soundVolume,
                                  min: 0.0,
                                  max: 1.0,
                                  divisions: 10,
                                  activeColor: const Color(0xFFFF9800),
                                  onChanged: (value) {
                                    setState(() => _soundVolume = value);
                                    widget.game.soundVolume = value;
                                    widget.game.updateMusicVolume();
                                    _saveSetting('soundVolume', value.toString());
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 6),

                      // Middle column - Controls & Reminder
                      Expanded(
                        child: Column(
                          children: [
                            Expanded(
                              child: _buildSettingCard(
                                icon: Icons.gamepad,
                                iconColor: const Color(0xFF2196F3),
                                title: 'Controls',
                                value: _showControls ? 'ON' : 'OFF',
                                control: Switch(
                                  value: _showControls,
                                  activeTrackColor: const Color(0xFF64B5F6),
                                  activeThumbColor: const Color(0xFF2196F3),
                                  onChanged: (value) {
                                    setState(() => _showControls = value);
                                    widget.game.showMobileControls = value;
                                    _saveSetting('showMobileControls', value ? '1' : '0');
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Expanded(
                              child: _buildSettingCard(
                                icon: Icons.notifications,
                                iconColor: const Color(0xFF9C27B0),
                                title: 'Reminder',
                                value: _dailyReminder ? 'ON' : 'OFF',
                                control: Switch(
                                  value: _dailyReminder,
                                  activeTrackColor: const Color(0xFFBA68C8),
                                  activeThumbColor: const Color(0xFF9C27B0),
                                  onChanged: (value) async {
                                    setState(() => _dailyReminder = value);
                                    _saveSetting('dailyReminder', value ? '1' : '0');
                                    if (value) {
                                      await NotificationService.scheduleDailyReminder();
                                    } else {
                                      await NotificationService.cancelNotification(400);
                                    }
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 6),

                      // Right column - Action buttons
                      SizedBox(
                        width: 70,
                        child: Column(
                          children: [
                            Expanded(
                              child: _buildActionButton(
                                icon: Icons.notifications_active,
                                label: 'Test',
                                color: const Color(0xFFFFC107),
                                onPressed: () async {
                                  await NotificationService.showInstantNotification(
                                    id: 999,
                                    title: '🎮 Test Notification',
                                    body: 'Notifications are working!',
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 6),
                            Expanded(
                              child: _buildActionButton(
                                icon: Icons.delete_forever,
                                label: 'Clear',
                                color: const Color(0xFFF44336),
                                onPressed: () => _showClearDataDialog(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

                // Footer with Back Button
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    color: Color(0xFF3D6B1F),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(8),
                      bottomRight: Radius.circular(8),
                    ),
                    border: Border(
                      top: BorderSide(color: Color(0xFFFFE66D), width: 2),
                    ),
                  ),
                  child: Center(
                    child: PixelButton(
                      imagePath: 'assets/images/Menu/Buttons/Back.png',
                      size: 40,
                      onPressed: () {
                        context.pop();
                        // Nếu đang trong pause menu thì không add MainMenu
                        if (!widget.game.overlays.isActive('PauseMenu')) {
                          widget.game.showMainMenu();
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSettingCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
    required Widget control,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF3D6B1F),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFB8D978), width: 2),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    color: Color(0xFFD4E89E),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          Transform.scale(
            scale: 0.85,
            child: control,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  void _showClearDataDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF2D5016),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFFFFE66D), width: 3),
        ),
        title: const Text(
          'Clear All Data?',
          style: TextStyle(color: Color(0xFFFFE66D), fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'This will delete all your progress, scores, and achievements. This action cannot be undone!',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('CANCEL', style: TextStyle(color: Color(0xFFB8D978))),
          ),
          TextButton(
            onPressed: () async {
              final db = await DatabaseService.database;
              await db.delete('local_scores');
              await db.delete('game_settings');
              await db.delete('achievements');
              
              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }
            },
            child: const Text(
              'DELETE',
              style: TextStyle(color: Color(0xFFF44336), fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
