import 'dart:math';

enum Round { ready, playing, paused, over }

class CatchGame {
  CatchGame({Random? random}) : random = random ?? Random() {
    restart();
  }

  final Random random;
  Round phase = Round.ready;
  int score = 0;
  int best = 0;
  int lives = 3;
  int target = 0;
  int shape = 0;
  double tray = 180;
  double x = 180;
  double y = 26;

  void restart() {
    phase = Round.ready;
    score = 0;
    lives = 3;
    target = 0;
    tray = 180;
    _spawn(first: true);
  }

  void _spawn({bool first = false}) {
    shape = first || random.nextDouble() < .7
        ? target
        : (target + 1 + random.nextInt(2)) % 3;
    x = 22 + random.nextDouble() * 316;
    y = 26;
  }

  void move(double position) {
    if (phase == Round.ready || phase == Round.playing) {
      tray = position.clamp(45.0, 315.0);
    }
  }

  void play() {
    if (phase == Round.ready || phase == Round.paused) phase = Round.playing;
  }

  void pause() {
    if (phase == Round.playing) phase = Round.paused;
  }

  void advance(double seconds) {
    if (phase != Round.playing) return;
    y += (155 + min(score * 9, 170)) * seconds.clamp(0.0, .05);
    if (y < 431) return;
    final caught = (x - tray).abs() <= 57;
    if (caught && shape == target) {
      score++;
      best = max(best, score);
      if (score % 5 == 0) target = (target + 1) % 3;
    } else if (caught || shape == target) {
      lives--;
    }
    if (lives == 0) {
      phase = Round.over;
    } else {
      _spawn();
    }
  }
}
