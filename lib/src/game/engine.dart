import 'dart:math';
import 'package:flutter/material.dart';
import 'models.dart';
import 'board_generator.dart';
import 'challenges.dart';

class GameEngine extends ChangeNotifier {
  GameState? _state;
  final Random _rng = Random();

  GameState? get state => _state;

  DiceRollResult? _lastResult;
  DiceRollResult? _pendingChallenge;

  /// Most recent dice roll result (for UI display).
  DiceRollResult? get lastResult => _lastResult;

  /// The roll that is waiting for a snake challenge to be completed/skipped.
  DiceRollResult? get pendingRoll => _pendingChallenge;

  bool get hasPendingChallenge => _pendingChallenge != null;

  void startGame(GameConfig config, List<String> playerNames) {
    final board = BoardGenerator.generate(config.boardSize);
    final players = <Player>[];
    final colors = [
      Colors.red, Colors.blue, Colors.green, Colors.orange,
      Colors.purple, Colors.teal, Colors.pink, Colors.amber,
      Colors.indigo, Colors.cyan, Colors.lime, Colors.deepOrange,
    ];
    for (int i = 0; i < playerNames.length; i++) {
      players.add(Player(
        id: 'p$i',
        name: playerNames[i],
        color: colors[i % colors.length],
      ));
    }
    _lastResult = null;
    _pendingChallenge = null;
    _state = GameState(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      config: config,
      players: players,
      board: board,
      createdAt: DateTime.now(),
    );
    notifyListeners();
  }

  void rollDice() {
    if (_state == null || _state!.isGameOver || _state!.isPaused) return;
    if (_pendingChallenge != null) return; // waiting for challenge

    final roll = _rng.nextInt(6) + 1;
    final currentPlayer = _state!.players[_state!.currentPlayerIndex];
    final newPos = currentPlayer.position + roll;

    if (newPos >= _state!.config.boardSize) {
      currentPlayer.finished = true;
      final result = DiceRollResult(
        playerIndex: _state!.currentPlayerIndex,
        roll: roll,
        fromPosition: currentPlayer.position,
        toPosition: _state!.config.boardSize,
        isWinner: true,
      );
      _lastResult = result;
      _pendingChallenge = null;
      _state = _state!.copyWith(
        players: List.from(_state!.players),
        winnerName: currentPlayer.name,
        isGameOver: true,
      );
      notifyListeners();
      return;
    }

    final tile = _state!.board.firstWhere((t) => t.position == newPos);
    int finalPos = newPos;
    bool hitSnake = false;

    if (tile.isSnake && tile.linkedPosition != null) {
      finalPos = tile.linkedPosition!;
      currentPlayer.challengeCount++;
      hitSnake = true;
    } else if (tile.isLadder && tile.linkedPosition != null) {
      finalPos = tile.linkedPosition!;
    }

    currentPlayer.position = finalPos;

    final result = DiceRollResult(
      playerIndex: _state!.currentPlayerIndex,
      roll: roll,
      fromPosition: newPos,
      toPosition: finalPos,
      isWinner: false,
      hitSnake: hitSnake,
      snakeChallenge: hitSnake
          ? ChallengeEngine.pickRandom(
              category: _state!.config.category,
              minPlayers: _state!.players.length,
              maxPlayers: _state!.players.length,
              excludeIds: _state!.usedChallengeIds,
              rng: _rng,
            )
          : null,
    );
    _lastResult = result;

    if (hitSnake) {
      _pendingChallenge = result; // turn waits until challenge resolved
    } else {
      _advanceTurn();
    }

    notifyListeners();
  }

  /// Complete the snake challenge and advance turn.
  void completeSnakeChallenge() {
    if (_state == null || _pendingChallenge == null) return;
    final challenge = _pendingChallenge!.snakeChallenge;
    if (challenge != null) {
      _state = _state!.copyWith(
        usedChallengeIds: List.from(_state!.usedChallengeIds)..add(challenge.id),
      );
    }
    _pendingChallenge = null;
    _advanceTurn();
    notifyListeners();
  }

  void skipSnakeChallenge() {
    if (_state == null || _pendingChallenge == null) return;
    _pendingChallenge = null;
    _advanceTurn();
    notifyListeners();
  }

  void _advanceTurn() {
    final newIdx = (_state!.currentPlayerIndex + 1) % _state!.players.length;
    int round = _state!.roundNumber;
    if (newIdx == 0) round++;
    _state = _state!.copyWith(
      players: List.from(_state!.players),
      currentPlayerIndex: newIdx,
      roundNumber: round,
      isPaused: false,
    );
  }

  void pauseGame() {
    if (_state == null) return;
    _state = _state!.copyWith(isPaused: true);
    notifyListeners();
  }

  void resumeGame() {
    if (_state == null) return;
    _state = _state!.copyWith(isPaused: false);
    notifyListeners();
  }

  GameState? saveGame() => _state;

  void loadGame(GameState state) {
    _state = state;
    _lastResult = null;
    _pendingChallenge = null;
    notifyListeners();
  }

  void resetGame() {
    _state = null;
    _lastResult = null;
    _pendingChallenge = null;
    notifyListeners();
  }
}

/// Result of a single dice roll.
class DiceRollResult {
  final int playerIndex;
  final int roll;
  final int fromPosition;
  final int toPosition;
  final bool isWinner;
  final bool hitSnake;
  final Challenge? snakeChallenge;

  DiceRollResult({
    required this.playerIndex,
    required this.roll,
    required this.fromPosition,
    required this.toPosition,
    this.isWinner = false,
    this.hitSnake = false,
    this.snakeChallenge,
  });
}
