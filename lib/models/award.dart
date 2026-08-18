class Award {
  final String id;
  final String title;
  final String year;
  final String description;
  final int order;

  const Award({
    required this.id,
    required this.title,
    required this.year,
    required this.description,
    this.order = 0,
  });

  Award copyWith({
    String? id,
    String? title,
    String? year,
    String? description,
    int? order,
  }) {
    return Award(
      id: id ?? this.id,
      title: title ?? this.title,
      year: year ?? this.year,
      description: description ?? this.description,
      order: order ?? this.order,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'year': year,
      'description': description,
      'order': order,
    };
  }

  factory Award.fromMap(Map<String, dynamic> map) {
    return Award(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      year: map['year'] ?? '',
      description: map['description'] ?? '',
      order: map['order'] ?? 0,
    );
  }
}
