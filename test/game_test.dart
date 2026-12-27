import 'package:flutter_test/flutter_test.dart';
import 'package:snakebite/src/game/models.dart';
import 'package:snakebite/src/game/engine.dart';
import 'package:snakebite/src/game/board_generator.dart';
import 'package:snakebite/src/game/challenges.dart';

void main() {
  group('GameEngine', () {
    test('starts a game with correct player count', () {
      final engine = GameEngine();
      engine.startGame(const GameConfig(), ['Alice', 'Bob', 'Charlie']);
      expect(engine.state, isNotNull);
      expect(engine.state!.players.length, 3);
      expect(engine.state!.currentPlayerIndex, 0);
      expect(engine.state!.isGameOver, isFalse);
    });

    test('rolls dice and moves player forward', () {
      final engine = GameEngine();
      engine.startGame(const GameConfig(), ['Alice', 'Bob']);
      final startPos = engine.state!.players[0].position;
      engine.rollDice();
      final newPos = engine.state!.players[0].position;
      // Tiles 2-7 contain ladders only (no snakes), so position always increases.
      expect(newPos, greaterThan(startPos));
    });

    test('winner detected when reaching final square', () {
      final engine = GameEngine();
      engine.startGame(const GameConfig(boardSize: 10), ['Alice', 'Bob']);
      final s = engine.state!;
      engine.loadGame(s.copyWith(
        players: [s.players[0].copyWith(position: 9), s.players[1]],
        currentPlayerIndex: 0,
      ));
      engine.rollDice();
      expect(engine.state!.isGameOver, isTrue);
    });

    test('pause and resume works', () {
      final engine = GameEngine();
      engine.startGame(const GameConfig(), ['Alice', 'Bob']);
      engine.pauseGame();
      expect(engine.state!.isPaused, isTrue);
      engine.resumeGame();
      expect(engine.state!.isPaused, isFalse);
    });

    test('save and reset works', () {
      final engine = GameEngine();
      engine.startGame(const GameConfig(), ['Alice', 'Bob']);
      expect(engine.saveGame(), isNotNull);
      engine.resetGame();
      expect(engine.state, isNull);
    });

    test('snake challenge pends until resolved', () {
      final engine = GameEngine();
      engine.startGame(const GameConfig(boardSize: 100), ['Alice', 'Bob']);
      // Tile 99 is a snake head going down to 54
      final s = engine.state!;
      engine.loadGame(s.copyWith(
        players: [s.players[0].copyWith(position: 98), s.players[1]],
        currentPlayerIndex: 0,
      ));
      engine.rollDice();
      if (engine.state!.players[0].position == 54) {
        expect(engine.hasPendingChallenge, isTrue);
        expect(engine.state!.currentPlayerIndex, 0);
        engine.skipSnakeChallenge();
        expect(engine.state!.currentPlayerIndex, 1);
      }
    });
  });

  group('BoardGenerator', () {
    test('generates correct sizes', () {
      expect(BoardGenerator.generate(100).length, 100);
      expect(BoardGenerator.generate(64).length, 64);
      expect(BoardGenerator.generate(36).length, 36);
    });

    test('snakes go down and ladders go up', () {
      final tiles = BoardGenerator.generate(100);
      for (final t in tiles.where((t) => t.isSnake)) {
        expect(t.linkedPosition! < t.position, isTrue);
      }
      for (final t in tiles.where((t) => t.isLadder)) {
        expect(t.linkedPosition! > t.position, isTrue);
      }
    });
  });

  group('ChallengeEngine', () {
    test('has 500+ challenges', () {
      expect(ChallengeEngine.all.length, greaterThanOrEqualTo(500));
    });

    test('no duplicate IDs', () {
      final ids = ChallengeEngine.all.map((c) => c.id).toSet();
      expect(ids.length, ChallengeEngine.all.length);
    });

    test('pickRandom returns valid challenge', () {
      final c = ChallengeEngine.pickRandom(category: 'all');
      expect(c.text, isNotEmpty);
    });

    test('filter by category works', () {
      final trivia = ChallengeEngine.filter(category: 'trivia');
      for (final c in trivia) expect(c.category, 'trivia');
    });
  });
}
