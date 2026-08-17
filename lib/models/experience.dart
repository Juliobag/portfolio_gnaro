class Experience {
  final String id;
  final String title;
  final String organization;
  final String period;
  final String description;

  const Experience({
    required this.id,
    required this.title,
    required this.organization,
    required this.period,
    required this.description,
  });

  Experience copyWith({
    String? id,
    String? title,
    String? organization,
    String? period,
    String? description,
  }) {
    return Experience(
      id: id ?? this.id,
      title: title ?? this.title,
      organization: organization ?? this.organization,
      period: period ?? this.period,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'organization': organization,
      'period': period,
      'description': description,
    };
  }

  factory Experience.fromMap(Map<String, dynamic> map) {
    return Experience(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      organization: map['organization'] ?? '',
      period: map['period'] ?? '',
      description: map['description'] ?? '',
    );
  }
}
