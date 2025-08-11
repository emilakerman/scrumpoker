class Player {
  final String id;
  final String name;
  final String roomId;
  final bool isCreator;
  final DateTime joinedAt;

  Player({
    required this.id,
    required this.name,
    required this.roomId,
    this.isCreator = false,
    required this.joinedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'roomId': roomId,
      'isCreator': isCreator,
      'joinedAt': joinedAt.millisecondsSinceEpoch,
    };
  }

  factory Player.fromMap(Map<String, dynamic> map) {
    return Player(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      roomId: map['roomId'] ?? '',
      isCreator: map['isCreator'] ?? false,
      joinedAt: DateTime.fromMillisecondsSinceEpoch(map['joinedAt'] ?? 0),
    );
  }

  Player copyWith({
    String? id,
    String? name,
    String? roomId,
    bool? isCreator,
    DateTime? joinedAt,
  }) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      roomId: roomId ?? this.roomId,
      isCreator: isCreator ?? this.isCreator,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }
}
