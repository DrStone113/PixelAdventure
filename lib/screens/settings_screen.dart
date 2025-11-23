import 'package:ct312h_project/pixel_adventure.dart';
import 'package:ct312h_project/services/database_service.dart';
import 'package:ct312h_project/services/notification_service.dart';
import 'package:ct312h_project/components/pixel_button.dart';
import 'package:flutter/material.dart';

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

    // Sync với game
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
    final isLandscape = size.width > size.height;
    final maxWidth = isLandscape ? size.width * 0.45 : size.width * 0.85;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          maxHeight: size.height * 0.75,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF2D5016), // Dark green
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFFE66D), width: 4), // Yellow border
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: const BoxDecoration(
                color: Color(0xFF3D6B1F),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
                border: Border(
                  bottom: BorderSide(color: Color(0xFFFFE66D), width: 2),
                ),
              ),
              child: const Text(
                'SETTINGS',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFFE66D),
                  letterSpacing: 2,
                ),
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                  // Title
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3D6B1F),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFFFE66D), width: 2),
                    ),
                    child: const Text(
                      'SETTINGS',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFFFE66D),
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Sound Toggle
                  _buildSettingCard(
                    icon: Icons.volume_up,
                    title: 'Sound Effects',
                    subtitle: _playSounds ? 'Enabled' : 'Disabled',
                    trailing: Switch(
                      value: _playSounds,
                      activeThumbColor: Colors.green,
                      onChanged: (value) {
                        setState(() => _playSounds = value);
                        widget.game.playSounds = value;
                        _saveSetting('playSounds', value ? '1' : '0');
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Volume Slider
                  _buildSettingCard(
                    icon: Icons.volume_down,
                    title: 'Volume',
                    subtitle: '${(_soundVolume * 100).toInt()}%',
                    trailing: SizedBox(
                      width: 150,
                      child: Slider(
                        value: _soundVolume,
                        min: 0.0,
                        max: 1.0,
                        divisions: 10,
                        activeColor: Colors.orange,
                        onChanged: (value) {
                          setState(() => _soundVolume = value);
                          widget.game.soundVolume = value;
                          _saveSetting('soundVolume', value.toString());
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Mobile Controls Toggle
                  _buildSettingCard(
                    icon: Icons.gamepad,
                    title: 'Mobile Controls',
                    subtitle: _showControls ? 'Visible' : 'Hidden',
                    trailing: Switch(
                      value: _showControls,
                      activeThumbColor: Colors.blue,
                      onChanged: (value) {
                        setState(() => _showControls = value);
                        widget.game.showMobileControls = value;
                        _saveSetting('showMobileControls', value ? '1' : '0');
                        // Note: Restart level to apply changes
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Daily Reminder Toggle
                  _buildSettingCard(
                    icon: Icons.notifications,
                    title: 'Daily Reminder',
                    subtitle: _dailyReminder ? 'Enabled at 8:00 PM' : 'Disabled',
                    trailing: Switch(
                      value: _dailyReminder,
                      activeThumbColor: Colors.purple,
                      onChanged: (value) async {
                        setState(() => _dailyReminder = value);
                        _saveSetting('dailyReminder', value ? '1' : '0');

                        if (value) {
                          await NotificationService.scheduleDailyReminder();
                          print('Daily reminder enabled at 8:00 PM');
                        } else {
                          await NotificationService.cancelNotification(400);
                          print('Daily reminder disabled');
                        }
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Test Notification Button
                  _buildActionButton(
                    icon: Icons.notifications_active,
                    label: 'Test Notification',
                    color: Colors.amber,
                    onPressed: () async {
                      await NotificationService.showInstantNotification(
                        id: 999,
                        title: '🎮 Test Notification',
                        body: 'Notifications are working!',
                      );
                    },
                  ),

                    const SizedBox(height: 10),

                    // Clear Data Button
                    _buildActionButton(
                      icon: Icons.delete_forever,
                      label: 'Clear All Data',
                      color: Colors.red,
                      onPressed: () => _showClearDataDialog(),
                    ),
                  ],
                ),
              ),
            ),

            // Footer with Back Button
            Container(
              padding: const EdgeInsets.all(12),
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
                  size: 48,
                  onPressed: () {
                    widget.game.overlays.remove('Settings');
                    widget.game.overlays.add('MainMenu');
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildSettingCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF3D6B1F),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFB8D978), width: 2),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFFD4E89E),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          trailing,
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
    return SizedBox(
      height: 50,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }

  void _showClearDataDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF211F30),
        title: const Text(
          'Clear All Data?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'This will delete all your progress, scores, and achievements. This action cannot be undone!',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () async {
              // Clear database
              final db = await DatabaseService.database;
              await db.delete('local_scores');
              await db.delete('game_settings');
              await db.delete('achievements');
              
              print('All data cleared successfully');
              Navigator.pop(context);
            },
            child: const Text(
              'DELETE',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
