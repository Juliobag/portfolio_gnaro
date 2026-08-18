class Experience {
  final String id;
  final String title;
  final String organization;
  final String period;
  final String description;
  final int order;

  const Experience({
    required this.id,
    required this.title,
    required this.organization,
    required this.period,
    required this.description,
    this.order = 0,
  });

  Experience copyWith({
    String? id,
    String? title,
    String? organization,
    String? period,
    String? description,
    int? order,
  }) {
    return Experience(
      id: id ?? this.id,
      title: title ?? this.title,
      organization: organization ?? this.organization,
      period: period ?? this.period,
      description: description ?? this.description,
      order: order ?? this.order,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'organization': organization,
      'period': period,
      'description': description,
      'order': order,
    };
  }

  factory Experience.fromMap(Map<String, dynamic> map) {
    return Experience(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      organization: map['organization'] ?? '',
      period: map['period'] ?? '',
      description: map['description'] ?? '',
      order: map['order'] ?? 0,
    );
  }
}
