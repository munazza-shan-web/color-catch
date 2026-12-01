import 'dart:math';

import 'package:color_catch/game.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('matching catches score and the target rotates at five', () {
    final game = CatchGame(random: Random(1))..play();
    for (var i = 0; i < 5; i++) {
      game
        ..shape = game.target
        ..x = 180
        ..y = 430;
      game.advance(.016);
    }
    expect(game.score, 5);
    expect(game.target, 1);
    expect(game.best, 5);
    expect(game.lives, 3);
    game.restart();
    expect(game.score, 0);
    expect(game.best, 5);
  });

  test('pause freezes the board and three misses end the round', () {
    final game = CatchGame()..play();
    game.pause();
    final y = game.y;
    game.advance(.05);
    expect(game.y, y);
    game.play();
    for (var i = 0; i < 3; i++) {
      game
        ..shape = game.target
        ..x = 22
        ..y = 430;
      game.advance(.016);
    }
    expect(game.phase, Round.over);
    expect(game.lives, 0);
  });
}
