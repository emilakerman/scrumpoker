import 'package:shared_preferences/shared_preferences.dart';
import '../models/room.dart';

class SessionService {
  static const String _roomIdKey = 'current_room_id';
  static const String _playerIdKey = 'current_player_id';
  static const String _playerNameKey = 'current_player_name';
  static const String _roomCodeKey = 'current_room_code';
  static const String _roomNameKey = 'current_room_name';
  static const String _isCreatorKey = 'is_creator';

  static Future<void> saveSession({
    required Room room,
    required String playerId,
    required String playerName,
    required bool isCreator,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await Future.wait([
      prefs.setString(_roomIdKey, room.id),
      prefs.setString(_playerIdKey, playerId),
      prefs.setString(_playerNameKey, playerName),
      prefs.setString(_roomCodeKey, room.code),
      prefs.setString(_roomNameKey, room.name),
      prefs.setBool(_isCreatorKey, isCreator),
    ]);
  }

  static Future<Map<String, dynamic>?> getSession() async {
    final prefs = await SharedPreferences.getInstance();

    final roomId = prefs.getString(_roomIdKey);
    final playerId = prefs.getString(_playerIdKey);
    final playerName = prefs.getString(_playerNameKey);
    final roomCode = prefs.getString(_roomCodeKey);
    final roomName = prefs.getString(_roomNameKey);
    final isCreator = prefs.getBool(_isCreatorKey);

    if (roomId == null ||
        playerId == null ||
        playerName == null ||
        roomCode == null ||
        roomName == null ||
        isCreator == null) {
      return null;
    }

    // Create a basic room object with stored data
    final room = Room(
      id: roomId,
      code: roomCode,
      name: roomName,
      creatorId: isCreator ? playerId : '',
      createdAt: DateTime.now(), // This will be updated from Firebase
    );

    return {
      'room': room,
      'playerId': playerId,
      'playerName': playerName,
      'isCreator': isCreator,
    };
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();

    await Future.wait([
      prefs.remove(_roomIdKey),
      prefs.remove(_playerIdKey),
      prefs.remove(_playerNameKey),
      prefs.remove(_roomCodeKey),
      prefs.remove(_roomNameKey),
      prefs.remove(_isCreatorKey),
    ]);
  }

  static Future<bool> hasActiveSession() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_roomIdKey) &&
        prefs.containsKey(_playerIdKey) &&
        prefs.containsKey(_playerNameKey);
  }
}
