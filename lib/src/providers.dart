import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'game/engine.dart';

final gameEngineProvider = ChangeNotifierProvider<GameEngine>((ref) => GameEngine());
