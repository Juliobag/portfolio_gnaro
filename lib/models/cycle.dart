import 'piece_theatre.dart';

class Cycle {
  final String id;
  final String title;
  final String description;
  final List<PieceTheatre> pieces;

  const Cycle({
    required this.id,
    required this.title,
    required this.description,
    required this.pieces,
  });

  Cycle copyWith({
    String? id,
    String? title,
    String? description,
    List<PieceTheatre>? pieces,
  }) {
    return Cycle(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      pieces: pieces ?? this.pieces,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'pieces': pieces.map((x) => x.toMap()).toList(),
    };
  }

  factory Cycle.fromMap(Map<String, dynamic> map) {
    return Cycle(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      pieces: List<PieceTheatre>.from(
          map['pieces']?.map((x) => PieceTheatre.fromMap(x)) ?? const []),
    );
  }
}
