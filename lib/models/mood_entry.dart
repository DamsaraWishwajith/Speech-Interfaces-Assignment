class MoodEntry {
  final int? id;
  final String mood;
  final String note;
  final DateTime dateTime;

  MoodEntry({
    this.id,
    required this.mood,
    required this.note,
    required this.dateTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'mood': mood,
      'note': note,
      'dateTime': dateTime.toIso8601String(),
    };
  }

  factory MoodEntry.fromMap(Map<String, dynamic> map) {
    return MoodEntry(
      id: map['id'] as int?,
      mood: map['mood'] as String,
      note: map['note'] as String,
      dateTime: DateTime.parse(map['dateTime'] as String),
    );
  }

  MoodEntry copyWith({
    int? id,
    String? mood,
    String? note,
    DateTime? dateTime,
  }) {
    return MoodEntry(
      id: id ?? this.id,
      mood: mood ?? this.mood,
      note: note ?? this.note,
      dateTime: dateTime ?? this.dateTime,
    );
  }
}
