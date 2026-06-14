class JournalEntry {
  final int? id;
  final String entry;
  final DateTime dateTime;

  JournalEntry({
    this.id,
    required this.entry,
    required this.dateTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'entry': entry,
      'dateTime': dateTime.toIso8601String(),
    };
  }

  factory JournalEntry.fromMap(Map<String, dynamic> map) {
    return JournalEntry(
      id: map['id'] as int?,
      entry: map['entry'] as String,
      dateTime: DateTime.parse(map['dateTime'] as String),
    );
  }

  JournalEntry copyWith({
    int? id,
    String? entry,
    DateTime? dateTime,
  }) {
    return JournalEntry(
      id: id ?? this.id,
      entry: entry ?? this.entry,
      dateTime: dateTime ?? this.dateTime,
    );
  }
}
