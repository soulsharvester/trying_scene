import 'dart:math' as math;

enum GamePhase {
  fillTheGap,
  transition,
  respectfulExit,
  shoeRackFinale,
  victory,
  gameOver,
}

enum MoveDirection {
  forward,
  left,
  right,
  back,
}

enum PrayerPosture {
  qiyam,
  ruku,
  sujud,
  tashahhud,
  salam,
}

enum NpcArchetype {
  quickSunnah,
  longNafl,
  seatedElder,
  aisleCrowd,
}

class GridPos {
  final int x;
  final int y;

  const GridPos(this.x, this.y);

  GridPos step(MoveDirection dir, {required bool phase2Inverted}) {
    final forwardDy = phase2Inverted ? 1 : -1;
    return switch (dir) {
      MoveDirection.forward => GridPos(x, y + forwardDy),
      MoveDirection.back => GridPos(x, y - forwardDy),
      MoveDirection.left => GridPos(x - 1, y),
      MoveDirection.right => GridPos(x + 1, y),
    };
  }

  @override
  bool operator ==(Object other) =>
      other is GridPos && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => '($x, $y)';
}

class StageConfig {
  final String id;
  final String name;
  final int columns; // 5 (Fajr/Dhuhr), 7 (Asr/Maghrib/Isha), 9 (Jumu'ah)
  final int rows;
  final int startingSutrahs;
  final double urgencySeconds;
  final String urgencyLabelStart;
  final String urgencyLabelMid;
  final String urgencyLabelLate;
  final int shoeRackChoices; // 6 up to 12
  final bool isEndless;

  const StageConfig({
    required this.id,
    required this.name,
    required this.columns,
    required this.rows,
    required this.startingSutrahs,
    required this.urgencySeconds,
    this.urgencyLabelStart = 'Mom is calling...',
    this.urgencyLabelMid = 'Missed call (2)!',
    this.urgencyLabelLate = "Dinner's getting cold!",
    this.shoeRackChoices = 6,
    this.isEndless = false,
  });

  double get tileSizeMeters => 1.0;

  double lerpHop(double t) {
    final clamped = t.clamp(0.0, 1.0);
    // Ease-out curve for snappy 0.14s grid hop
    return 1.0 - math.pow(1.0 - clamped, 2.2).toDouble();
  }
}