import 'package:flutter/foundation.dart';
import '../db/database_helper.dart';
import '../models/journal_entry.dart';

class JournalProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  List<JournalEntry> _entries = [];
  bool _loading = false;

  List<JournalEntry> get entries => _entries;
  bool get loading => _loading;

  Future<void> loadEntries() async {
    _loading = true;
    notifyListeners();
    _entries = await _db.getAllJournalEntries();
    _loading = false;
    notifyListeners();
  }

  Future<void> addEntry(String text) async {
    final entry = JournalEntry(
      entry: text,
      dateTime: DateTime.now(),
    );
    await _db.insertJournal(entry);
    await loadEntries();
  }

  Future<void> updateEntry(JournalEntry entry) async {
    await _db.updateJournal(entry);
    await loadEntries();
  }

  Future<void> deleteEntry(int id) async {
    await _db.deleteJournal(id);
    await loadEntries();
  }
}
