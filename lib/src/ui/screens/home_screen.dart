import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/app_theme.dart';
import '../../providers.dart';
import 'game_screen.dart';
import 'game_setup_screen.dart';
import 'how_to_play_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.watch(gameEngineProvider);
    final savedGame = engine.state;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [SnakeBiteTheme.primary, SnakeBiteTheme.primaryDark],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.public, size: 80, color: SnakeBiteTheme.accent),
                  const SizedBox(height: 16),
                  const Text('SnakeBite', style: TextStyle(
                    fontSize: 52,
                    fontWeight: FontWeight.w900,
                    color: SnakeBiteTheme.textLight,
                    letterSpacing: 1,
                  )),
                  const Text('Snakes, Ladders & Truth or Dare', style: TextStyle(
                    fontSize: 18,
                    color: SnakeBiteTheme.accentLight,
                    fontWeight: FontWeight.w500,
                  )),
                  const SizedBox(height: 48),
                  _HomeButton(
                    icon: Icons.play_arrow_rounded,
                    label: 'New Game',
                    onTap: () => _navigateToSetup(context),
                  ),
                  if (savedGame != null && !savedGame.isGameOver)
                    _HomeButton(
                      icon: Icons.save_rounded,
                      label: 'Resume Game',
                      onTap: () => _navigateToGame(context),
                    ),
                  _HomeButton(
                    icon: Icons.help_outline_rounded,
                    label: 'How to Play',
                    onTap: () => _navigateToHelp(context),
                  ),
                  _HomeButton(
                    icon: Icons.settings_rounded,
                    label: 'Settings',
                    onTap: () => _showSettings(context),
                  ),
                  const SizedBox(height: 40),
                  const Text('Made with ❤️ in India', style: TextStyle(
                    color: Colors.white70, fontSize: 12,
                  )),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _navigateToSetup(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const GameSetupScreen()));
  }

  void _navigateToGame(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const GameScreen()));
  }

  void _navigateToHelp(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const HowToPlayScreen()));
  }

  void _showSettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SwitchListTile(
              title: const Text('Dark Theme'),
              value: Theme.of(ctx).brightness == Brightness.dark,
              onChanged: (v) {},
            ),
            SwitchListTile(
              title: const Text('Sound Effects'),
              value: true,
              onChanged: (v) {},
            ),
            SwitchListTile(
              title: const Text('Haptic Feedback'),
              value: true,
              onChanged: (v) {},
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }
}

class _HomeButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _HomeButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: SizedBox(
        width: 280,
        height: 56,
        child: ElevatedButton.icon(
          onPressed: onTap,
          icon: Icon(icon, size: 24),
          label: Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          style: ElevatedButton.styleFrom(
            backgroundColor: SnakeBiteTheme.accent,
            foregroundColor: SnakeBiteTheme.textDark,
            elevation: 4,
          ),
        ),
      ),
    );
  }
}
