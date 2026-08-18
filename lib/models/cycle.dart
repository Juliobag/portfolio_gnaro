import 'piece_theatre.dart';

class Cycle {
  final String id;
  final String title;
  final String description;
  final List<PieceTheatre> pieces;
  final int order;

  const Cycle({
    required this.id,
    required this.title,
    required this.description,
    required this.pieces,
    this.order = 0,
  });

  Cycle copyWith({
    String? id,
    String? title,
    String? description,
    List<PieceTheatre>? pieces,
    int? order,
  }) {
    return Cycle(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      pieces: pieces ?? this.pieces,
      order: order ?? this.order,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'pieces': pieces.map((x) => x.toMap()).toList(),
      'order': order,
    };
  }

  factory Cycle.fromMap(Map<String, dynamic> map) {
    return Cycle(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      pieces: List<PieceTheatre>.from(
          map['pieces']?.map((x) => PieceTheatre.fromMap(x)) ?? const []),
      order: map['order'] ?? 0,
    );
  }
}
