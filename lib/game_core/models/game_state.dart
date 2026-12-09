import 'grid_types.dart';
import 'worshipper_npc.dart';

class AdabCard {
  final String id;
  final String title;
  final String lesson;
  final String citation;
  final String category;

  const AdabCard({
    required this.id,
    required this.title,
    required this.lesson,
    required this.citation,
    required this.category,
  });
}

class ShoeOption {
  final int index;
  final String label;
  final int colorHex;
  final bool isEquippedMatch;
  final bool isUncleLoafer;

  const ShoeOption({
    required this.index,
    required this.label,
    required this.colorHex,
    required this.isEquippedMatch,
    this.isUncleLoafer = false,
  });
}

class SutrahGameState {
  final StageConfig stage;
  GamePhase phase;
  GridPos playerPos;
  GridPos previousPos;
  double hopProgress; // 0.0 -> 1.0 over 0.14s
  bool isHopping;

  int adabHearts; // Starts at 3
  int maxHearts;
  int adabScore;
  double dhikrMultiplier; // Starts at 1.0x, +0.5x on Dhikr hold
  int sabrBonuses;
  int sutrahsRemaining;
  int snoozeCharges;
  double urgencyRemaining;
  double transitionTimer; // 1.5s serene transition
  double dhikrHoldTimer; // 1.5s hold on Dhikr tile
  int dirhamsEarned;
  int adabXp;
  bool secondChanceUsed;
  String statusBanner;
  String? lastUnlockedCardId;

  final Set<GridPos> pillars;
  final Set<GridPos> placedSutrahs;
  final Set<GridPos> dhikrTiles;
  final Set<GridPos> seatedShoulderTiles;
  final List<WorshipperNpc> npcs;
  final List<ShoeOption> shoeRackOptions;
  final Set<String> unlockedCardIds;

  SutrahGameState({
    required this.stage,
    required this.phase,
    required this.playerPos,
    required this.previousPos,
    this.hopProgress = 1.0,
    this.isHopping = false,
    this.adabHearts = 3,
    this.maxHearts = 3,
    this.adabScore = 0,
    this.dhikrMultiplier = 1.0,
    this.sabrBonuses = 0,
    required this.sutrahsRemaining,
    this.snoozeCharges = 1,
    required this.urgencyRemaining,
    this.transitionTimer = 0.0,
    this.dhikrHoldTimer = 0.0,
    this.dirhamsEarned = 0,
    this.adabXp = 0,
    this.secondChanceUsed = false,
    this.statusBanner = 'Find a spot near Row 1 before iqamah!',
    this.lastUnlockedCardId,
    Set<GridPos>? pillars,
    Set<GridPos>? placedSutrahs,
    Set<GridPos>? dhikrTiles,
    Set<GridPos>? seatedShoulderTiles,
    List<WorshipperNpc>? npcs,
    List<ShoeOption>? shoeRackOptions,
    Set<String>? unlockedCardIds,
  })  : pillars = pillars ?? {},
        placedSutrahs = placedSutrahs ?? {},
        dhikrTiles = dhikrTiles ?? {},
        seatedShoulderTiles = seatedShoulderTiles ?? {},
        npcs = npcs ?? [],
        shoeRackOptions = shoeRackOptions ?? [],
        unlockedCardIds = unlockedCardIds ?? {};

  int get adabRank => (adabXp ~/ 250) + 1;

  String get adabRankTitle {
    if (adabRank <= 3) return 'First-Timer';
    if (adabRank <= 7) return 'Saff Regular';
    if (adabRank <= 12) return 'Fajr Regular';
    return 'Masjid Guardian';
  }
}