import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../game/engine.dart';
import '../../game/models.dart';
import '../../providers.dart';
import '../../theme/app_theme.dart';
import 'game_setup_screen.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> with SingleTickerProviderStateMixin {
  bool _rolling = false;
  int? _lastRoll;
  DiceRollResult? _lastResult;
  bool _showChallenge = false;
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _animController.addStatusListener((status) {
      if (status == AnimationStatus.completed) _animController.reverse();
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _onRoll() {
    final engine = ref.read(gameEngineProvider);
    if (engine.state == null || engine.state!.isGameOver || engine.state!.isPaused) return;
    if (engine.hasPendingChallenge) return; // waiting for challenge completion
    setState(() { _rolling = true; _lastRoll = null; _showChallenge = false; });
    _animController.forward().then((_) {
      engine.rollDice();
      final result = engine.lastResult;
      setState(() {
        _lastRoll = result?.roll;
        _rolling = false;
        _lastResult = result;
      });
      if (result?.hitSnake == true && result?.snakeChallenge != null) {
        Future.delayed(const Duration(milliseconds: 400), () {
          if (mounted) {
            setState(() => _showChallenge = true);
          }
        });
      }
    });
  }

  void _skipChallenge() {
    setState(() { _showChallenge = false; });
    ref.read(gameEngineProvider).skipSnakeChallenge();
  }

  void _completeChallenge() {
    setState(() { _showChallenge = false; });
    ref.read(gameEngineProvider).completeSnakeChallenge();
  }

  @override
  Widget build(BuildContext context) {
    final engine = ref.watch(gameEngineProvider);
    final state = engine.state;

    if (state == null) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: LinearGradient(colors: [SnakeBiteTheme.primary, SnakeBiteTheme.primaryDark])),
          child: const Center(child: Text('No game in progress', style: TextStyle(color: Colors.white, fontSize: 20))),
        ),
      );
    }

    // Challenge screen on top
    if (_showChallenge && _lastResult?.snakeChallenge != null) {
      return _ChallengeScreen(
        challenge: _lastResult!.snakeChallenge!,
        playerName: state.players[_lastResult!.playerIndex].name,
        onSkip: _skipChallenge,
        onComplete: _completeChallenge,
      );
    }

    // Game over
    if (state.isGameOver) {
      return _GameOverScreen(state: state, onNewGame: () {
        ref.read(gameEngineProvider).resetGame();
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const GameSetupScreen()));
      });
    }

    final currentPlayer = state.players.isEmpty ? null : state.players[state.currentPlayerIndex];
    final boardTiles = _buildBoardTiles(state);

    return Scaffold(
      appBar: AppBar(
        title: Text('Round ${state.roundNumber}'),
        actions: [IconButton(onPressed: () { engine.pauseGame(); _showPauseMenu(); }, icon: const Icon(Icons.more_vert))],
      ),
      body: Column(
        children: [
          // Turn indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: currentPlayer?.color ?? SnakeBiteTheme.primary,
            child: Row(
              children: [
                CircleAvatar(backgroundColor: Colors.white30, radius: 16, child: Text(currentPlayer?.name[0].toUpperCase() ?? '?', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                const SizedBox(width: 12),
                Expanded(child: Text(currentPlayer?.name ?? '?', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600))),
                Text('Pos: ${currentPlayer?.position ?? 0}', style: const TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          // Board
          Expanded(child: Column(children: boardTiles)),
          // Dice area
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: SnakeBiteTheme.surface,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, -2))],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: _rolling || engine.hasPendingChallenge ? null : _onRoll,
                  child: AnimatedBuilder(
                    animation: _animController,
                    builder: (ctx, child) {
                      final rotation = _animController.value * 4 * pi;
                      return Transform.rotate(
                        angle: rotation,
                        child: Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: SnakeBiteTheme.accent,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8)],
                          ),
                          child: Center(
                            child: _lastRoll != null
                                ? Text('$_lastRoll', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: SnakeBiteTheme.textDark))
                                : const Text('?', style: TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: SnakeBiteTheme.textDark)),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 24),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_lastRoll != null ? 'Rolled: $_lastRoll' : 'Tap to roll', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                    Text('${state.players.length} players', style: const TextStyle(fontSize: 14, color: Colors.grey)),
                    if (_lastResult?.hitSnake == true) const Text('🐍 Snake bite!', style: TextStyle(fontSize: 13, color: SnakeBiteTheme.snakeColor)),
                  ],
                ),
                const Spacer(),
                Column(
                  children: [
                    IconButton(onPressed: () => _showPauseMenu(), icon: const Icon(Icons.pause_circle, size: 40, color: SnakeBiteTheme.primary)),
                    TextButton.icon(onPressed: () => _showPlayersList(state.players), icon: const Icon(Icons.people, size: 18), label: const Text('Players')),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  int _gridSize(int boardSize) => boardSize == 36 ? 6 : boardSize == 64 ? 8 : 10;

  List<Widget> _buildBoardTiles(GameState state) {
    final gridSize = _gridSize(state.config.boardSize);
    final tiles = state.board;
    final rows = <List<Tile>>[];
    for (int row = gridSize - 1; row >= 0; row--) {
      final rowTiles = <Tile>[];
      for (int col = 0; col < gridSize; col++) {
        int pos;
        if (row % 2 == 0) {
          pos = row * gridSize + col + 1;
        } else {
          pos = (row + 1) * gridSize - col;
        }
        if (pos <= state.config.boardSize) {
          final tile = tiles.firstWhere((t) => t.position == pos, orElse: () => Tile(position: pos));
          rowTiles.add(tile);
        }
      }
      rows.add(rowTiles);
    }
    return rows.map((row) {
      return Expanded(
        child: Row(children: row.map((tile) => _TileWidget(tile: tile, players: state.players)).toList()),
      );
    }).toList();
  }

  void _showPauseMenu() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Game Paused'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(title: const Text('Resume'), leading: const Icon(Icons.play_arrow), onTap: () { Navigator.pop(ctx); ref.read(gameEngineProvider).resumeGame(); }),
          ListTile(title: const Text('Save & Exit'), leading: const Icon(Icons.save), onTap: () { Navigator.pop(ctx); Navigator.pop(context); }),
          ListTile(title: const Text('Quit'), leading: const Icon(Icons.exit_to_app), onTap: () { ref.read(gameEngineProvider).resetGame(); Navigator.pop(ctx); Navigator.pop(context); }),
        ]),
      ),
    );
  }

  void _showPlayersList(List<Player> players) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Players'),
        content: Column(mainAxisSize: MainAxisSize.min, children: players.map((p) => ListTile(
          leading: CircleAvatar(backgroundColor: p.color, radius: 10),
          title: Text(p.name),
          trailing: Text('Pos: ${p.position}'),
        )).toList()),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
      ),
    );
  }
}

class _TileWidget extends StatelessWidget {
  final Tile tile;
  final List<Player> players;

  const _TileWidget({required this.tile, required this.players});

  @override
  Widget build(BuildContext context) {
    final isSnake = tile.isSnake;
    final isLadder = tile.isLadder;
    final playersHere = players.where((p) => p.position == tile.position).toList();
    final bgColor = isSnake
        ? SnakeBiteTheme.snakeColor.withOpacity(0.2)
        : isLadder
            ? SnakeBiteTheme.ladderColor.withOpacity(0.15)
            : (tile.position % 2 == 0) ? SnakeBiteTheme.boardBg : Colors.white;

    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(1),
        decoration: BoxDecoration(color: bgColor, border: Border.all(color: Colors.grey.shade300, width: 0.5)),
        child: Stack(
          children: [
            Positioned(top: 1, left: 1, child: Text('${tile.position}', style: TextStyle(fontSize: 7, color: Colors.grey.shade600))),
            if (isSnake) const Positioned(bottom: 1, right: 1, child: Icon(Icons.arrow_downward, size: 8, color: SnakeBiteTheme.snakeColor)),
            if (isLadder) const Positioned(bottom: 1, right: 1, child: Icon(Icons.arrow_upward, size: 8, color: SnakeBiteTheme.ladderColor)),
            if (playersHere.isNotEmpty)
              Positioned.fill(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: playersHere.map((p) => Container(
                    margin: const EdgeInsets.symmetric(vertical: 0.5),
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(color: p.color, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 0.5)),
                  )).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ChallengeScreen extends StatelessWidget {
  final Challenge challenge;
  final String playerName;
  final VoidCallback onSkip;
  final VoidCallback onComplete;

  const _ChallengeScreen({required this.challenge, required this.playerName, required this.onSkip, required this.onComplete});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(colors: [SnakeBiteTheme.snakeColor, SnakeBiteTheme.primaryDark])),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🐍 Snake Bite!', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: SnakeBiteTheme.accent)),
                const SizedBox(height: 8),
                Text('$playerName slid down!', style: const TextStyle(fontSize: 20, color: Colors.white70)),
                const SizedBox(height: 32),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
                  child: Column(
                    children: [
                      Text('${_typeEmoji(challenge.type)} ${challenge.type.name.toUpperCase()}', style: const TextStyle(fontSize: 16, color: SnakeBiteTheme.accentLight, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 16),
                      Text(challenge.text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, color: Colors.white, fontWeight: FontWeight.w500, height: 1.4)),
                    ],
                  ),
                ),
                Text('Difficulty: ${'⭐' * challenge.difficulty}', style: const TextStyle(fontSize: 14, color: Colors.white60)),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(onPressed: onSkip, icon: const Icon(Icons.skip_next), label: const Text('Skip', style: TextStyle(fontSize: 16)), style: ElevatedButton.styleFrom(backgroundColor: Colors.white24, foregroundColor: Colors.white, elevation: 0)),
                    const SizedBox(width: 24),
                    ElevatedButton.icon(onPressed: onComplete, icon: const Icon(Icons.check_circle), label: const Text('Done!', style: TextStyle(fontSize: 16)), style: ElevatedButton.styleFrom(backgroundColor: SnakeBiteTheme.accent, foregroundColor: SnakeBiteTheme.textDark)),
                  ],
                ),
                if (challenge.minPlayers > 2) Padding(padding: const EdgeInsets.only(top: 16), child: Text('Min ${challenge.minPlayers} players', style: const TextStyle(fontSize: 13, color: Colors.white60))),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _typeEmoji(ChallengeType t) => {
        ChallengeType.truth: '💬', ChallengeType.dare: '🔥', ChallengeType.comedy: '😂',
        ChallengeType.acting: '🎭', ChallengeType.singing: '🎤', ChallengeType.dancing: '💃',
        ChallengeType.creativity: '🎨', ChallengeType.trivia: '🧠', ChallengeType.team: '🤝',
        ChallengeType.icebreaker: '✨', ChallengeType.duel: '⚔️',
      }[t] ?? '🎲';
}

class _GameOverScreen extends StatelessWidget {
  final GameState state;
  final VoidCallback onNewGame;

  const _GameOverScreen({required this.state, required this.onNewGame});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(colors: [SnakeBiteTheme.accent, SnakeBiteTheme.primary])),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.emoji_events, size: 80, color: Colors.amber),
                const SizedBox(height: 16),
                const Text('🎉', style: TextStyle(fontSize: 48)),
                const SizedBox(height: 8),
                Text('${state.winnerName ?? "Unknown"} wins!', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: Colors.white)),
                const SizedBox(height: 24),
                Text('Completed in ${state.roundNumber} rounds', style: const TextStyle(fontSize: 18, color: Colors.white70)),
                const SizedBox(height: 8),
                Text('${state.players.length} players', style: const TextStyle(fontSize: 16, color: Colors.white60)),
                const SizedBox(height: 8),
                ...state.players.map((p) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(backgroundColor: p.color, radius: 8),
                      const SizedBox(width: 8),
                      Text('${p.name} — ${p.challengeCount} challenges', style: const TextStyle(color: Colors.white70)),
                    ],
                  ),
                )),
                const SizedBox(height: 40),
                ElevatedButton.icon(
                  onPressed: onNewGame,
                  icon: const Icon(Icons.replay),
                  label: const Text('Play Again', style: TextStyle(fontSize: 18)),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: SnakeBiteTheme.primary, padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16)),
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                  icon: const Icon(Icons.home, color: Colors.white70),
                  label: const Text('Home', style: TextStyle(color: Colors.white70)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
