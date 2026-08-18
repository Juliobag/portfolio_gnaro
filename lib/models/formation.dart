class Formation {
  final String id;
  final String date;
  final String title;
  final String trainer;
  final int order;

  const Formation({
    required this.id,
    required this.date,
    required this.title,
    required this.trainer,
    this.order = 0,
  });

  Formation copyWith({
    String? id,
    String? date,
    String? title,
    String? trainer,
    int? order,
  }) {
    return Formation(
      id: id ?? this.id,
      date: date ?? this.date,
      title: title ?? this.title,
      trainer: trainer ?? this.trainer,
      order: order ?? this.order,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'title': title,
      'trainer': trainer,
      'order': order,
    };
  }

  factory Formation.fromMap(Map<String, dynamic> map) {
    return Formation(
      id: map['id'] ?? '',
      date: map['date'] ?? '',
      title: map['title'] ?? '',
      trainer: map['trainer'] ?? '',
      order: map['order'] ?? 0,
    );
  }
}
