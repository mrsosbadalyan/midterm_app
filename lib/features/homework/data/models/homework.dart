import 'dart:convert';

class Homework {
  final String id;
  final String subject;
  final String title;
  final DateTime due;
  final bool completed;

  const Homework({
    required this.id,
    required this.subject,
    required this.title,
    required this.due,
    this.completed = false,
  });

  Homework copyWith({
    String? id,
    String? subject,
    String? title,
    DateTime? due,
    bool? completed,
  }) {
    return Homework(
      id: id ?? this.id,
      subject: subject ?? this.subject,
      title: title ?? this.title,
      due: due ?? this.due,
      completed: completed ?? this.completed,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'subject': subject,
    'title': title,
    'due': due.toIso8601String(),
    'completed': completed,
  };

  factory Homework.fromMap(Map<String, dynamic> map) => Homework(
    id: map['id'] as String,
    subject: map['subject'] as String,
    title: map['title'] as String,
    due: DateTime.parse(map['due'] as String),
    completed: (map['completed'] as bool?) ?? false, // robust default
  );

  String toJson() => json.encode(toMap());
  factory Homework.fromJson(String source) =>
      Homework.fromMap(json.decode(source));
}
