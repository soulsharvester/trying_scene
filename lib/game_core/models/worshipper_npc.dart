import 'grid_types.dart';

class WorshipperNpc {
  final String id;
  final NpcArchetype archetype;
  GridPos position;
  PrayerPosture posture;
  double cycleElapsed;
  final double cycleDuration;
  int sightlineBumps;
  bool hasAmberHalo;
  bool hasSutrahInFront;
  final bool hasBuiltInBarrier; // e.g., pillar or chair-back

  WorshipperNpc({
    required this.id,
    required this.archetype,
    required this.position,
    this.posture = PrayerPosture.qiyam,
    this.cycleElapsed = 0.0,
    double? cycleDuration,
    this.sightlineBumps = 0,
    this.hasAmberHalo = false,
    this.hasSutrahInFront = false,
    this.hasBuiltInBarrier = false,
  }) : cycleDuration = cycleDuration ?? _defaultCycle(archetype);

  static double _defaultCycle(NpcArchetype archetype) => switch (archetype) {
    NpcArchetype.quickSunnah => 7.5, // 6–9s cycle
    NpcArchetype.longNafl => 22.0, // 20s+ cycle
    NpcArchetype.seatedElder => 14.0,
    NpcArchetype.aisleCrowd => 3.5,
  };

  bool get isPraying =>
      archetype == NpcArchetype.quickSunnah ||
          archetype == NpcArchetype.longNafl ||
          archetype == NpcArchetype.seatedElder;

  /// Worshippers face downward toward the viewer/Qibla (-Y is forward in hall coords),
  /// so their sightline projects onto (x, y - 1) [sujud] and (x, y - 2) [buffer].
  GridPos get sujudTile => GridPos(position.x, position.y - 1);
  GridPos get bufferTile => GridPos(position.x, position.y - 2);

  bool get isBufferCleared => hasSutrahInFront || hasBuiltInBarrier;

  /// Returns true if [pos] is currently a restricted sightline tile for this worshipper.
  bool blocksTile(GridPos pos) {
    if (!isPraying) return pos == position;
    if (pos == position) return true;
    if (pos == sujudTile) return true;
    if (pos == bufferTile && !isBufferCleared) return true;
    return false;
  }

  /// Progress around the prayer cycle in [0.0, 1.0].
  double get cycleProgress =>
      cycleDuration <= 0 ? 0 : (cycleElapsed % cycleDuration) / cycleDuration;

  /// Advances posture timer and returns true if the worshipper just completed Taslim.
  bool advance(double dt) {
    cycleElapsed += dt;
    if (archetype == NpcArchetype.aisleCrowd) {
      return false;
    }

    final p = cycleProgress;
    final previousPosture = posture;

    if (p < 0.25) {
      posture = PrayerPosture.qiyam;
    } else if (p < 0.45) {
      posture = PrayerPosture.ruku;
    } else if (p < 0.72) {
      posture = PrayerPosture.sujud;
    } else if (p < 0.90) {
      posture = PrayerPosture.tashahhud;
    } else {
      posture = PrayerPosture.salam;
    }

    return previousPosture != PrayerPosture.salam &&
        posture == PrayerPosture.salam;
  }
}