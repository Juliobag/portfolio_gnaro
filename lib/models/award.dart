class Award {
  final String id;
  final String title;
  final String year;
  final String description;

  const Award({
    required this.id,
    required this.title,
    required this.year,
    required this.description,
  });

  Award copyWith({
    String? id,
    String? title,
    String? year,
    String? description,
  }) {
    return Award(
      id: id ?? this.id,
      title: title ?? this.title,
      year: year ?? this.year,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'year': year,
      'description': description,
    };
  }

  factory Award.fromMap(Map<String, dynamic> map) {
    return Award(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      year: map['year'] ?? '',
      description: map['description'] ?? '',
    );
  }
}
