class Vote {
  final String id;
  final String playerId;
  final String playerName;
  final String roomId;
  final String? storyId;
  final String? value; // null means not voted yet
  final DateTime createdAt;

  Vote({
    required this.id,
    required this.playerId,
    required this.playerName,
    required this.roomId,
    this.storyId,
    this.value,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'playerId': playerId,
      'playerName': playerName,
      'roomId': roomId,
      'storyId': storyId,
      'value': value,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  factory Vote.fromMap(Map<String, dynamic> map) {
    return Vote(
      id: map['id'] ?? '',
      playerId: map['playerId'] ?? '',
      playerName: map['playerName'] ?? '',
      roomId: map['roomId'] ?? '',
      storyId: map['storyId'],
      value: map['value'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
    );
  }

  Vote copyWith({
    String? id,
    String? playerId,
    String? playerName,
    String? roomId,
    String? storyId,
    String? value,
    DateTime? createdAt,
  }) {
    return Vote(
      id: id ?? this.id,
      playerId: playerId ?? this.playerId,
      playerName: playerName ?? this.playerName,
      roomId: roomId ?? this.roomId,
      storyId: storyId ?? this.storyId,
      value: value ?? this.value,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
