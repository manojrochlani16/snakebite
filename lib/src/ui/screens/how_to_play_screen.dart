import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('How to Play')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Section(title: '🎯 Objective', content: 'Be the first player to reach the final square (100, 64, or 36). Roll the dice, climb ladders, watch out for snakes!'),
          _Section(title: '🎲 Dice', content: 'Tap the dice to roll. Higher numbers move you further. Land exactly on the final square to win.'),
          _Section(title: '🪜 Ladders', content: 'Landing on a ladder bottom automatically climbs you up. No challenge needed!'),
          _Section(title: '🐍 Snakes', content: 'Landing on a snake head triggers a Truth or Dare challenge. Complete it or skip it — then slide down the snake.'),
          _Section(title: '🤫 Skipping', content: 'You can skip any challenge without penalty. Participation is always voluntary.'),
          _Section(title: '👥 Players', content: '2 to 12 players. Choose names, colors and avatars before starting.'),
          _Section(title: '📱 Game Modes', content: 'Shared Device — pass the phone around. Local Network — play on multiple devices on the same Wi-Fi. Online — private rooms with voice chat.'),
          _Section(title: '🎨 Customization', content: 'Choose board size (36, 64, 100), match length, and challenge category. Create your own private challenges.'),
          _Section(title: '📊 Categories', content: 'Classic, Friends Party, Family Fun, Couples, Office Icebreakers, Kids & Family, Indian Heritage, Comedy, Icebreakers, and more.'),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String content;

  const _Section({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        title: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: SnakeBiteTheme.primary)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(content, style: const TextStyle(fontSize: 14, height: 1.5)),
        ),
      ),
    );
  }
}
