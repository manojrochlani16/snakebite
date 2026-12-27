import 'package:flutter/material.dart';

enum GameMode { sharedDevice, localNetwork, online }
enum MatchLength { short, standard, extended }
enum ChallengeType { truth, dare, comedy, acting, singing, dancing, creativity, trivia, team, icebreaker, duel }

enum TileType { normal, snakeHead, snakeBody, snakeTail, ladderBottom, ladderTop }

class Tile {
  final int position;
  final TileType type;
  final int? linkedPosition; // where snake sends you or ladder takes you
  Tile({required this.position, this.type = TileType.normal, this.linkedPosition});

  bool get isSnake => type == TileType.snakeHead;
  bool get isLadder => type == TileType.ladderBottom;
}

class Challenge {
  final String id;
  final ChallengeType type;
  final String text;
  final String category; // 'classic','friends','family','couples','office','kids','heritage'
  final int difficulty; // 1-5
  final int minPlayers;
  final int? maxPlayers; // null = any
  final bool isCustom;
  final DateTime? createdAt;

  const Challenge({
    required this.id,
    required this.type,
    required this.text,
    required this.category,
    this.difficulty = 1,
    this.minPlayers = 2,
    this.maxPlayers,
    this.isCustom = false,
    this.createdAt,
  });

  Challenge copyWith({
    String? id,
    ChallengeType? type,
    String? text,
    String? category,
    int? difficulty,
    int? minPlayers,
    int? maxPlayers,
    bool? isCustom,
    DateTime? createdAt,
  }) {
    return Challenge(
      id: id ?? this.id,
      type: type ?? this.type,
      text: text ?? this.text,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      minPlayers: minPlayers ?? this.minPlayers,
      maxPlayers: maxPlayers ?? this.maxPlayers,
      isCustom: isCustom ?? this.isCustom,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class Player {
  final String id;
  String name;
  int position;
  Color color;
  bool finished;
  int challengeCount;

  Player({
    required this.id,
    required this.name,
    this.position = 1,
    this.color = Colors.blue,
    this.finished = false,
    this.challengeCount = 0,
  });

  Player copyWith({
    String? id,
    String? name,
    int? position,
    Color? color,
    bool? finished,
    int? challengeCount,
  }) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      position: position ?? this.position,
      color: color ?? this.color,
      finished: finished ?? this.finished,
      challengeCount: challengeCount ?? this.challengeCount,
    );
  }
}

class GameConfig {
  final GameMode mode;
  final MatchLength matchLength;
  final int boardSize; // 36, 64, or 100
  final String category;
  final int maxPlayers;
  final bool allowContinuingAfterWin;
  final int turnTimerSeconds;
  final int challengeTimerSeconds;
  final bool allowSkip;

  const GameConfig({
    this.mode = GameMode.sharedDevice,
    this.matchLength = MatchLength.standard,
    this.boardSize = 100,
    this.category = 'classic',
    this.maxPlayers = 8,
    this.allowContinuingAfterWin = false,
    this.turnTimerSeconds = 0, // 0 = no timer
    this.challengeTimerSeconds = 60,
    this.allowSkip = true,
  });
}

class GameState {
  final String id;
  final GameConfig config;
  final List<Player> players;
  final List<Tile> board;
  int currentPlayerIndex;
  bool isPaused;
  bool isGameOver;
  String? winnerName;
  final DateTime createdAt;
  final List<String> usedChallengeIds;
  final int roundNumber;

  GameState({
    required this.id,
    required this.config,
    required this.players,
    required this.board,
    this.currentPlayerIndex = 0,
    this.isPaused = false,
    this.isGameOver = false,
    this.winnerName,
    required this.createdAt,
    this.usedChallengeIds = const [],
    this.roundNumber = 1,
  });

  GameState copyWith({
    String? id,
    GameConfig? config,
    List<Player>? players,
    List<Tile>? board,
    int? currentPlayerIndex,
    bool? isPaused,
    bool? isGameOver,
    String? winnerName,
    DateTime? createdAt,
    List<String>? usedChallengeIds,
    int? roundNumber,
  }) {
    return GameState(
      id: id ?? this.id,
      config: config ?? this.config,
      players: players ?? this.players,
      board: board ?? this.board,
      currentPlayerIndex: currentPlayerIndex ?? this.currentPlayerIndex,
      isPaused: isPaused ?? this.isPaused,
      isGameOver: isGameOver ?? this.isGameOver,
      winnerName: winnerName ?? this.winnerName,
      createdAt: createdAt ?? this.createdAt,
      usedChallengeIds: usedChallengeIds ?? this.usedChallengeIds,
      roundNumber: roundNumber ?? this.roundNumber,
    );
  }
}
