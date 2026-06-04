class JournalEntry {
  final String id;
  final String text;
  final String mood;
  final double confidence;
  final DateTime date;

  JournalEntry({
    required this.id,
    required this.text,
    required this.mood,
    required this.confidence,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'text': text,
    'mood': mood,
    'confidence': confidence,
    'date': date.toIso8601String(),
  };

  factory JournalEntry.fromMap(Map<String, dynamic> json) => JournalEntry(
    id: json['id'],
    text: json['text'],
    mood: json['mood'],
    confidence: json['confidence'],
    date: DateTime.parse(json['date']),
  );
}
