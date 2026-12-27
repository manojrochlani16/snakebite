import 'models.dart';

class BoardGenerator {
  static List<Tile> generate(int size) {
    final tiles = <Tile>[];
    // Classic Snakes and Ladders layout
    switch (size) {
      case 36:
        _generateClassic36(tiles);
        break;
      case 64:
        _generateClassic64(tiles);
        break;
      case 100:
      default:
        _generateClassic100(tiles);
    }
    return tiles;
  }

  static void _generateClassic36(List<Tile> tiles) {
    for (int i = 1; i <= 36; i++) {
      tiles.add(Tile(position: i));
    }
    // Snakes
    _placeSnake(tiles, 32, 10);
    _placeSnake(tiles, 29, 7);
    _placeSnake(tiles, 26, 3);
    _placeSnake(tiles, 21, 6);
    _placeSnake(tiles, 17, 4);
    _placeSnake(tiles, 14, 2);
    // Ladders
    _placeLadder(tiles, 4, 16);
    _placeLadder(tiles, 9, 27);
    _placeLadder(tiles, 13, 31);
    _placeLadder(tiles, 20, 35);
  }

  static void _generateClassic64(List<Tile> tiles) {
    for (int i = 1; i <= 64; i++) {
      tiles.add(Tile(position: i));
    }
    // Snakes
    _placeSnake(tiles, 60, 40);
    _placeSnake(tiles, 55, 32);
    _placeSnake(tiles, 50, 28);
    _placeSnake(tiles, 45, 18);
    _placeSnake(tiles, 38, 14);
    _placeSnake(tiles, 30, 10);
    _placeSnake(tiles, 22, 6);
    // Ladders
    _placeLadder(tiles, 4, 35);
    _placeLadder(tiles, 12, 48);
    _placeLadder(tiles, 20, 42);
    _placeLadder(tiles, 33, 58);
    _placeLadder(tiles, 52, 62);
  }

  static void _generateClassic100(List<Tile> tiles) {
    for (int i = 1; i <= 100; i++) {
      tiles.add(Tile(position: i));
    }
    // Classic Snakes
    _placeSnake(tiles, 99, 54);
    _placeSnake(tiles, 95, 72);
    _placeSnake(tiles, 92, 51);
    _placeSnake(tiles, 83, 19);
    _placeSnake(tiles, 74, 53);
    _placeSnake(tiles, 69, 33);
    _placeSnake(tiles, 64, 36);
    _placeSnake(tiles, 59, 46);
    _placeSnake(tiles, 52, 11);
    _placeSnake(tiles, 48, 9);
    _placeSnake(tiles, 43, 20);
    // Classic Ladders
    _placeLadder(tiles, 2, 38);
    _placeLadder(tiles, 7, 14);
    _placeLadder(tiles, 8, 31);
    _placeLadder(tiles, 15, 26);
    _placeLadder(tiles, 21, 42);
    _placeLadder(tiles, 28, 84);
    _placeLadder(tiles, 36, 44);
    _placeLadder(tiles, 51, 67);
    _placeLadder(tiles, 71, 91);
    _placeLadder(tiles, 78, 98);
    _placeLadder(tiles, 87, 94);
  }

  static void _placeSnake(List<Tile> tiles, int head, int tail) {
    final headTile = tiles.firstWhere((t) => t.position == head);
    tiles[tiles.indexOf(headTile)] = Tile(
      position: head,
      type: TileType.snakeHead,
      linkedPosition: tail,
    );
  }

  static void _placeLadder(List<Tile> tiles, int bottom, int top) {
    final bottomTile = tiles.firstWhere((t) => t.position == bottom);
    tiles[tiles.indexOf(bottomTile)] = Tile(
      position: bottom,
      type: TileType.ladderBottom,
      linkedPosition: top,
    );
  }
}
