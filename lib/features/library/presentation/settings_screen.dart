import 'package:flutter/material.dart';
import '../domain/settings_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final SettingsService _settingsService = SettingsService();
  int _currentWpm = 300;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final wpm = await _settingsService.getDefaultWpm();
    setState(() {
      _currentWpm = wpm;
    });
  }

  Future<void> _saveSettings(int wpm) async {
    await _settingsService.setDefaultWpm(wpm);
    setState(() {
      _currentWpm = wpm;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Default Reading Speed (WPM)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Words Per Minute:'),
                Text(
                  '$_currentWpm',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Slider(
              value: _currentWpm.toDouble(),
              min: 100,
              max: 1200,
              divisions: 22, // Steps of 50
              label: _currentWpm.round().toString(),
              onChanged: (double value) {
                setState(() {
                  _currentWpm = value.toInt();
                });
              },
              onChangeEnd: (double value) {
                _saveSettings(value.toInt());
              },
            ),
          ],
        ),
      ),
    );
  }
}
