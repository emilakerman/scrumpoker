import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/room.dart';
import '../models/player.dart';
import '../models/vote.dart';

class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const _uuid = Uuid();

  // Room operations
  static Future<Map<String, dynamic>> createRoom(
    String roomName,
    String creatorName,
  ) async {
    final roomCode = _generateRoomCode();
    final roomId = _uuid.v4();
    final creatorId = _uuid.v4();

    final room = Room(
      id: roomId,
      code: roomCode,
      name: roomName,
      creatorId: creatorId,
      createdAt: DateTime.now(),
    );

    final player = Player(
      id: creatorId,
      name: creatorName,
      roomId: roomId,
      isCreator: true,
      joinedAt: DateTime.now(),
    );

    // Create room and add creator as player in a batch
    final batch = _firestore.batch();
    batch.set(_firestore.collection('rooms').doc(roomId), room.toMap());
    batch.set(_firestore.collection('players').doc(creatorId), player.toMap());

    await batch.commit();
    return {'room': room, 'playerId': creatorId};
  }

  static Future<Map<String, dynamic>> joinRoom(
    String roomCode,
    String playerName,
  ) async {
    final roomQuery =
        await _firestore
            .collection('rooms')
            .where('code', isEqualTo: roomCode.toUpperCase())
            .limit(1)
            .get();

    if (roomQuery.docs.isEmpty) {
      throw Exception('Room not found');
    }

    final room = Room.fromMap(roomQuery.docs.first.data());
    final playerId = _uuid.v4();

    final player = Player(
      id: playerId,
      name: playerName,
      roomId: room.id,
      joinedAt: DateTime.now(),
    );

    await _firestore.collection('players').doc(playerId).set(player.toMap());
    return {'room': room, 'playerId': playerId};
  }

  static Stream<Room?> roomStream(String roomId) {
    return _firestore
        .collection('rooms')
        .doc(roomId)
        .snapshots()
        .map((doc) => doc.exists ? Room.fromMap(doc.data()!) : null);
  }

  static Stream<List<Player>> playersStream(String roomId) {
    return _firestore
        .collection('players')
        .where('roomId', isEqualTo: roomId)
        .orderBy('joinedAt')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Player.fromMap(doc.data())).toList(),
        );
  }

  static Stream<List<Vote>> votesStream(String roomId) {
    return _firestore
        .collection('votes')
        .where('roomId', isEqualTo: roomId)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Vote.fromMap(doc.data())).toList(),
        );
  }

  // Room actions
  static Future<void> updateRoom(Room room) async {
    await _firestore.collection('rooms').doc(room.id).update(room.toMap());
  }

  static Future<void> startVoting(String roomId, String story) async {
    // Clear existing votes
    final votesQuery =
        await _firestore
            .collection('votes')
            .where('roomId', isEqualTo: roomId)
            .get();

    final batch = _firestore.batch();
    for (var doc in votesQuery.docs) {
      batch.delete(doc.reference);
    }

    // Update room
    batch.update(_firestore.collection('rooms').doc(roomId), {
      'currentStory': story,
      'votingActive': true,
      'showVotes': false,
    });

    await batch.commit();
  }

  static Future<void> submitVote(
    String roomId,
    String playerId,
    String playerName,
    String value,
  ) async {
    // Use a batch to ensure atomicity
    final batch = _firestore.batch();

    // First, find and remove any existing votes for this player
    final existingVotesQuery =
        await _firestore
            .collection('votes')
            .where('roomId', isEqualTo: roomId)
            .where('playerId', isEqualTo: playerId)
            .get();

    for (var doc in existingVotesQuery.docs) {
      batch.delete(doc.reference);
    }

    // Then add the new vote
    final voteId = _uuid.v4();
    final vote = Vote(
      id: voteId,
      playerId: playerId,
      playerName: playerName,
      roomId: roomId,
      value: value,
      createdAt: DateTime.now(),
    );

    batch.set(_firestore.collection('votes').doc(voteId), vote.toMap());

    // Commit all changes atomically
    await batch.commit();
  }

  static Future<void> removeVote(String roomId, String playerId) async {
    final votesQuery =
        await _firestore
            .collection('votes')
            .where('roomId', isEqualTo: roomId)
            .where('playerId', isEqualTo: playerId)
            .get();

    final batch = _firestore.batch();
    for (var doc in votesQuery.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  static Future<void> revealVotes(String roomId) async {
    await _firestore.collection('rooms').doc(roomId).update({
      'showVotes': true,
    });
  }

  static Future<void> endVoting(String roomId) async {
    await _firestore.collection('rooms').doc(roomId).update({
      'votingActive': false,
      'showVotes': false,
      'currentStory': null,
    });
  }

  static Future<void> leaveRoom(String playerId) async {
    await _firestore.collection('players').doc(playerId).delete();
  }

  static String _generateRoomCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    return String.fromCharCodes(
      Iterable.generate(
        6,
        (_) => chars.codeUnitAt(random.nextInt(chars.length)),
      ),
    );
  }

  // Get current player votes for a room
  static Future<Map<String, String?>> getCurrentVotes(String roomId) async {
    final votesQuery =
        await _firestore
            .collection('votes')
            .where('roomId', isEqualTo: roomId)
            .get();

    final Map<String, String?> votes = {};
    for (var doc in votesQuery.docs) {
      final vote = Vote.fromMap(doc.data());
      votes[vote.playerId] = vote.value;
    }
    return votes;
  }
}
