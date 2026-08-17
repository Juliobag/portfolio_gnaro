class PieceTheatre {
  final String id;
  final String title;
  final String summary;
  final String extract;
  final String? imageUrl;

  const PieceTheatre({
    required this.id,
    required this.title,
    required this.summary,
    required this.extract,
    this.imageUrl,
  });

  PieceTheatre copyWith({
    String? id,
    String? title,
    String? summary,
    String? extract,
    String? imageUrl,
  }) {
    return PieceTheatre(
      id: id ?? this.id,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      extract: extract ?? this.extract,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'summary': summary,
      'extract': extract,
      'imageUrl': imageUrl,
    };
  }

  factory PieceTheatre.fromMap(Map<String, dynamic> map) {
    return PieceTheatre(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      summary: map['summary'] ?? '',
      extract: map['extract'] ?? '',
      imageUrl: map['imageUrl'],
    );
  }
}
