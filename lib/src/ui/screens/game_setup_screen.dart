import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../game/models.dart';
import '../../theme/app_theme.dart';
import '../../providers.dart';
import 'game_screen.dart';

class GameSetupScreen extends ConsumerStatefulWidget {
  const GameSetupScreen({super.key});

  @override
  ConsumerState<GameSetupScreen> createState() => _GameSetupScreenState();
}

class _GameSetupScreenState extends ConsumerState<GameSetupScreen> {
  final _nameControllers = <TextEditingController>[];
  GameMode _mode = GameMode.sharedDevice;
  MatchLength _length = MatchLength.standard;
  int _boardSize = 100;
  String _category = 'classic';

  final _categories = {
    'classic': 'Classic',
    'friends': 'Friends Party',
    'family': 'Family Fun',
    'couples': 'Couples',
    'office': 'Office Icebreakers',
    'kids': 'Kids & Family',
    'heritage': 'Indian Heritage',
    'comedy': 'Comedy',
    'icebreaker': 'Icebreakers',
  };

  @override
  void initState() {
    super.initState();
    _nameControllers.add(TextEditingController());
  }

  @override
  void dispose() {
    for (final c in _nameControllers) c.dispose();
    super.dispose();
  }

  void _addPlayer() {
    if (_nameControllers.length >= 12) return;
    setState(() => _nameControllers.add(TextEditingController()));
  }

  void _removePlayer(int idx) {
    if (_nameControllers.length <= 2) return;
    _nameControllers[idx].dispose();
    setState(() => _nameControllers.removeAt(idx));
  }

  void _startGame() {
    final names = _nameControllers.map((c) => c.text.trim()).where((t) => t.isNotEmpty).toList();
    if (names.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please add at least 2 players')));
      return;
    }
    final config = GameConfig(
      mode: _mode,
      matchLength: _length,
      boardSize: _boardSize,
      category: _category,
      maxPlayers: 12,
    );
    ref.read(gameEngineProvider).startGame(config, names);
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const GameScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Game Setup')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionCard('Game Mode', [
            SegmentedButton<GameMode>(
              segments: const [
                ButtonSegment(value: GameMode.sharedDevice, label: Text('Shared'), icon: Icon(Icons.people_alt_rounded)),
                ButtonSegment(value: GameMode.localNetwork, label: Text('Local Net'), icon: Icon(Icons.wifi_rounded)),
                ButtonSegment(value: GameMode.online, label: Text('Online'), icon: Icon(Icons.public_rounded)),
              ],
              selected: {_mode},
              onSelectionChanged: (s) => setState(() => _mode = s.first),
            ),
          ]),
          const SizedBox(height: 16),
          _sectionCard('Board Size', [
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 36, label: Text('Quick (36)')),
                ButtonSegment(value: 64, label: Text('Standard (64)')),
                ButtonSegment(value: 100, label: Text('Classic (100)')),
              ],
              selected: {_boardSize},
              onSelectionChanged: (s) => setState(() => _boardSize = s.first),
            ),
          ]),
          const SizedBox(height: 16),
          _sectionCard('Match Length', [
            SegmentedButton<MatchLength>(
              segments: const [
                ButtonSegment(value: MatchLength.short, label: Text('Short')),
                ButtonSegment(value: MatchLength.standard, label: Text('Standard')),
                ButtonSegment(value: MatchLength.extended, label: Text('Extended')),
              ],
              selected: {_length},
              onSelectionChanged: (s) => setState(() => _length = s.first),
            ),
          ]),
          const SizedBox(height: 16),
          _sectionCard('Challenge Category', [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.entries.map((e) {
                final isSel = _category == e.key;
                return ChoiceChip(
                  label: Text(e.value),
                  selected: isSel,
                  onSelected: (v) => setState(() => _category = e.key),
                );
              }).toList(),
            ),
          ]),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Players', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              if (_nameControllers.length < 12)
                IconButton(onPressed: _addPlayer, icon: const Icon(Icons.add_circle, color: SnakeBiteTheme.accent), tooltip: 'Add Player'),
            ],
          ),
          ...List.generate(_nameControllers.length, (i) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  _PlayerColorDot(color: _playerColor(i)),
                  Expanded(
                    child: TextField(
                      controller: _nameControllers[i],
                      decoration: InputDecoration(
                        hintText: 'Player ${i + 1} name',
                        prefixIcon: Icon(Icons.person, color: _playerColor(i)),
                      ),
                    ),
                  ),
                  if (_nameControllers.length > 2)
                    IconButton(onPressed: () => _removePlayer(i), icon: const Icon(Icons.remove_circle, color: SnakeBiteTheme.error)),
                ],
              ),
            );
          }),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _startGame,
              icon: const Icon(Icons.play_arrow, size: 28),
              label: const Text('Start Game', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: SnakeBiteTheme.accent,
                foregroundColor: SnakeBiteTheme.textDark,
                padding: const EdgeInsets.symmetric(vertical: 18),
                elevation: 8,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard(String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: SnakeBiteTheme.primary)),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Color _playerColor(int idx) {
    final colors = [Colors.red, Colors.blue, Colors.green, Colors.orange, Colors.purple, Colors.teal, Colors.pink, Colors.amber, Colors.indigo, Colors.cyan, Colors.lime, Colors.deepOrange];
    return colors[idx % colors.length];
  }
}

class _PlayerColorDot extends StatelessWidget {
  final Color color;

  const _PlayerColorDot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      margin: const EdgeInsets.only(right: 8),
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
