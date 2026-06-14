import 'package:flutter/foundation.dart';
import '../db/database_helper.dart';
import '../models/mood_entry.dart';

class MoodProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  List<MoodEntry> _moods = [];
  bool _loading = false;

  List<MoodEntry> get moods => _moods;
  bool get loading => _loading;

  Future<void> loadMoods() async {
    _loading = true;
    notifyListeners();
    _moods = await _db.getAllMoods();
    _loading = false;
    notifyListeners();
  }

  Future<void> addMood(String mood, String note) async {
    final entry = MoodEntry(
      mood: mood,
      note: note,
      dateTime: DateTime.now(),
    );
    await _db.insertMood(entry);
    await loadMoods();
  }

  Future<void> deleteMood(int id) async {
    await _db.deleteMood(id);
    await loadMoods();
  }

  Map<String, int> get moodCounts {
    final counts = <String, int>{};
    for (final m in _moods) {
      counts[m.mood] = (counts[m.mood] ?? 0) + 1;
    }
    return counts;
  }
}
