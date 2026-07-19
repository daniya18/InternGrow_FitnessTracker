class Activity {
  final int? id;
  final String title;
  final String type;
  final int duration;
  final int calories;
  final DateTime date;

  Activity({
    this.id,
    required this.title,
    required this.type,
    required this.duration,
    required this.calories,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'type': type,
      'duration': duration,
      'calories': calories,
      'date': date.toIso8601String(),
    };
  }

  factory Activity.fromMap(Map<String, dynamic> map) {
    return Activity(
      id: map['id'] as int?,
      title: map['title'] as String,
      type: map['type'] as String,
      duration: map['duration'] as int,
      calories: map['calories'] as int,
      date: DateTime.parse(map['date'] as String),
    );
  }
}