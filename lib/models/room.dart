class Room {
  final String id;
  final String code;
  final String name;
  final String creatorId;
  final String? currentStory;
  final bool votingActive;
  final bool showVotes;
  final DateTime createdAt;

  Room({
    required this.id,
    required this.code,
    required this.name,
    required this.creatorId,
    this.currentStory,
    this.votingActive = false,
    this.showVotes = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'creatorId': creatorId,
      'currentStory': currentStory,
      'votingActive': votingActive,
      'showVotes': showVotes,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  factory Room.fromMap(Map<String, dynamic> map) {
    return Room(
      id: map['id'] ?? '',
      code: map['code'] ?? '',
      name: map['name'] ?? '',
      creatorId: map['creatorId'] ?? '',
      currentStory: map['currentStory'],
      votingActive: map['votingActive'] ?? false,
      showVotes: map['showVotes'] ?? false,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
    );
  }

  Room copyWith({
    String? id,
    String? code,
    String? name,
    String? creatorId,
    String? currentStory,
    bool? votingActive,
    bool? showVotes,
    DateTime? createdAt,
  }) {
    return Room(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      creatorId: creatorId ?? this.creatorId,
      currentStory: currentStory ?? this.currentStory,
      votingActive: votingActive ?? this.votingActive,
      showVotes: showVotes ?? this.showVotes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
