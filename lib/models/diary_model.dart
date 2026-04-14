class DiaryEntry {
  final String id;
  final String title;
  final String content;
  final String mood; // "Positive", "Neutral", or "Negative"
  final DateTime date;
  final bool isFavourite;

  DiaryEntry({
    required this.id,
    required this.title,
    required this.content,
    required this.mood,
    required this.date,
    this.isFavourite = false,
  });

  // Convert Firestore data → DiaryEntry object
  factory DiaryEntry.fromMap(String id, Map<String, dynamic> map) {
    return DiaryEntry(
      id: id,
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      mood: map['mood'] ?? 'Neutral',
      date: DateTime.parse(map['date']),
      isFavourite: map['isFavourite'] ?? false,
    );
  }

  // Convert DiaryEntry object → Firestore data
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'content': content,
      'mood': mood,
      'date': date.toIso8601String(),
      'isFavourite': isFavourite,
    };
  }
}
