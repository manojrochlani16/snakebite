import 'dart:async';
import 'dart:convert';

/// Mode B: Local network multiplayer (stub for future WebSocket implementation)
class LocalNetworkManager {
  static final LocalNetworkManager _instance = LocalNetworkManager._internal();
  factory LocalNetworkManager() => _instance;
  LocalNetworkManager._internal();

  bool _isHost = false;
  final List<Map<String, dynamic>> _messages = [];
  final StreamController<Map<String, dynamic>> _incomingController = StreamController.broadcast();
  final StreamController<String> _playerJoinedController = StreamController.broadcast();

  bool get isHost => _isHost;
  bool get isConnected => false;
  int get connectedClients => 0;

  Stream<Map<String, dynamic>> get onMessage => _incomingController.stream;
  Stream<String> get onPlayerJoined => _playerJoinedController.stream;

  Future<String> hostSession(String playerName) async {
    _isHost = true;
    _broadcast({'type': 'host_ready', 'host': playerName});
    return 'snakebite-local-${DateTime.now().millisecondsSinceEpoch}';
  }

  Future<bool> joinSession(String roomCode, String playerName) async {
    _broadcast({'type': 'player_joined', 'player': playerName, 'room': roomCode});
    return true;
  }

  void broadcastGameState(Map<String, dynamic> gameState) {
    _messages.add({'type': 'game_state', ...gameState, 'timestamp': DateTime.now().toIso8601String()});
    _broadcast({'type': 'game_state', ...gameState});
  }

  void broadcastDiceRoll(int playerIndex, int roll) {
    _messages.add({'type': 'dice_roll', 'player': playerIndex, 'roll': roll});
    _broadcast({'type': 'dice_roll', 'player': playerIndex, 'roll': roll});
  }

  void broadcastChallenge(String playerId, Map<String, dynamic> challenge) {
    _messages.add({'type': 'challenge', 'player': playerId, ...challenge});
    _broadcast({'type': 'challenge', 'player': playerId, ...challenge});
  }

  void sendChat(String fromPlayer, String text) {
    _messages.add({'type': 'chat', 'from': fromPlayer, 'text': text});
    _broadcast({'type': 'chat', 'from': fromPlayer, 'text': text});
  }

  Future<void> disconnect() async {
    _isHost = false;
    await _incomingController.close();
    await _playerJoinedController.close();
  }

  void _broadcast(Map<String, dynamic> message) {
    _incomingController.add(message);
  }
}
