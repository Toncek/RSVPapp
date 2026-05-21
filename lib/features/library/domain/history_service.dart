import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';

class HistoryItem {
  final String path;
  final String name;
  final int currentIndex;
  final int wpm;
  final DateTime lastAccessed;

  HistoryItem({
    required this.path,
    required this.name,
    required this.currentIndex,
    required this.wpm,
    required this.lastAccessed,
  });

  Map<String, dynamic> toJson() => {
    'path': path,
    'name': name,
    'currentIndex': currentIndex,
    'wpm': wpm,
    'lastAccessed': lastAccessed.toIso8601String(),
  };

  factory HistoryItem.fromJson(Map<String, dynamic> json) => HistoryItem(
    path: json['path'],
    name: json['name'],
    currentIndex: json['currentIndex'],
    wpm: json['wpm'] ?? 300,
    lastAccessed: DateTime.parse(json['lastAccessed']),
  );
}

class HistoryService {
  static const String _historyKey = 'book_history';

  Future<List<HistoryItem>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final String? historyJson = prefs.getString(_historyKey);
    if (historyJson == null) return [];

    final List<dynamic> decoded = jsonDecode(historyJson);
    return decoded.map((item) => HistoryItem.fromJson(item)).toList();
  }

  Future<void> saveHistoryItem(HistoryItem item) async {
    final prefs = await SharedPreferences.getInstance();
    final List<HistoryItem> history = await getHistory();

    // Remove existing entry for same path to update it to the top
    history.removeWhere((h) => h.path == item.path);

    // Add to top
    history.insert(0, item);

    // Optional: limit history size
    if (history.length > 50) {
      history.removeLast();
    }

    final String encoded = jsonEncode(history.map((h) => h.toJson()).toList());
    await prefs.setString(_historyKey, encoded);
  }

  Future<void> updateProgress(String path, int currentIndex, int wpm) async {
    final prefs = await SharedPreferences.getInstance();
    final List<HistoryItem> history = await getHistory();

    final int index = history.indexWhere((h) => h.path == path);
    if (index != -1) {
      final existing = history[index];
      history[index] = HistoryItem(
        path: existing.path,
        name: existing.name,
        currentIndex: currentIndex,
        wpm: wpm,
        lastAccessed: DateTime.now(), // Update access time on progress change
      );

      final String encoded = jsonEncode(
        history.map((h) => h.toJson()).toList(),
      );
      await prefs.setString(_historyKey, encoded);
    } else {
      // If it doesn't exist, we should create it
      final name = path.split(Platform.pathSeparator).last;
      final newItem = HistoryItem(
        path: path,
        name: name,
        currentIndex: currentIndex,
        wpm: wpm,
        lastAccessed: DateTime.now(),
      );
      history.insert(0, newItem);

      if (history.length > 50) {
        history.removeLast();
      }

      final String encoded = jsonEncode(
        history.map((h) => h.toJson()).toList(),
      );
      await prefs.setString(_historyKey, encoded);
    }
  }

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);
  }
}
