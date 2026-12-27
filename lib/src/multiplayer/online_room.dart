import 'dart:async';

/// Mode C: Online private rooms with simulated infrastructure
class OnlineRoomManager {
  static final OnlineRoomManager _instance = OnlineRoomManager._internal();
  factory OnlineRoomManager() => _instance;
  OnlineRoomManager._internal();

  bool _isConnected = false;
  String? _roomId;
  String? _playerId;
  final List<Map<String, dynamic>> _participants = [];
  final StreamController<Map<String, dynamic>> _eventController = StreamController.broadcast();

  bool get isConnected => _isConnected;
  String? get roomId => _roomId;
  List<Map<String, dynamic>> get participants => List.unmodifiable(_participants);

  Stream<Map<String, dynamic>> get onEvent => _eventController.stream;

  /// Create a private room (host)
  Future<String> createRoom(String playerName) async {
    _roomId = 'sb-${DateTime.now().millisecondsSinceEpoch}';
    _playerId = 'host';
    _participants.add({'id': _playerId, 'name': playerName, 'isHost': true, 'muted': false, 'videoOn': false});
    _isConnected = true;
    _eventController.add({'type': 'room_created', 'roomId': _roomId, 'host': playerName});
    return _roomId!;
  }

  /// Join an existing room via invitation
  Future<bool> joinRoom(String inviteCode, String playerName) async {
    _roomId = inviteCode;
    _playerId = 'p${_participants.length}';
    _participants.add({'id': _playerId, 'name': playerName, 'isHost': false, 'muted': false, 'videoOn': false});
    _isConnected = true;
    _eventController.add({'type': 'player_joined', 'name': playerName, 'id': _playerId});
    return true;
  }

  /// Mute/unmute audio
  void toggleMute() {
    final meIdx = _participants.indexWhere((p) => p['id'] == _playerId);
    if (meIdx >= 0) {
      final me = _participants[meIdx];
      me['muted'] = !(me['muted'] ?? false);
      _eventController.add({'type': 'mute_changed', 'id': _playerId, 'muted': me['muted']});
    }
  }

  /// Toggle video on/off
  void toggleVideo() {
    final meIdx = _participants.indexWhere((p) => p['id'] == _playerId);
    if (meIdx >= 0) {
      final me = _participants[meIdx];
      me['videoOn'] = !(me['videoOn'] ?? false);
      _eventController.add({'type': 'video_changed', 'id': _playerId, 'videoOn': me['videoOn']});
    }
  }

  /// Host removes a participant
  void removeParticipant(String participantId) {
    _participants.removeWhere((p) => p['id'] == participantId);
    _eventController.add({'type': 'participant_removed', 'id': participantId});
  }

  /// Leave the room
  Future<void> leaveRoom() async {
    _isConnected = false;
    _roomId = null;
    _participants.clear();
    await _eventController.close();
  }
}
