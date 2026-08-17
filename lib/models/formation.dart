class Formation {
  final String id;
  final String date;
  final String title;
  final String trainer;

  const Formation({
    required this.id,
    required this.date,
    required this.title,
    required this.trainer,
  });

  Formation copyWith({
    String? id,
    String? date,
    String? title,
    String? trainer,
  }) {
    return Formation(
      id: id ?? this.id,
      date: date ?? this.date,
      title: title ?? this.title,
      trainer: trainer ?? this.trainer,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'title': title,
      'trainer': trainer,
    };
  }

  factory Formation.fromMap(Map<String, dynamic> map) {
    return Formation(
      id: map['id'] ?? '',
      date: map['date'] ?? '',
      title: map['title'] ?? '',
      trainer: map['trainer'] ?? '',
    );
  }
}
