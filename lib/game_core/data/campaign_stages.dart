import 'dart:math';
import '../models/game_state.dart';
import '../models/grid_types.dart';
import '../models/worshipper_npc.dart';

class CampaignStages {
  static const List<StageConfig> world1Stages = [
    StageConfig(
      id: '1.1',
      name: '1.1 Fajr',
      columns: 5,
      rows: 12,
      startingSutrahs: 2,
      urgencySeconds: 55,
      shoeRackChoices: 6,
    ),
    StageConfig(
      id: '1.2',
      name: '1.2 Dhuhr',
      columns: 5,
      rows: 14,
      startingSutrahs: 2,
      urgencySeconds: 55,
      shoeRackChoices: 7,
    ),
    StageConfig(
      id: '1.3',
      name: '1.3 Asr',
      columns: 7,
      rows: 16,
      startingSutrahs: 2,
      urgencySeconds: 60,
      shoeRackChoices: 8,
    ),
    StageConfig(
      id: '1.4',
      name: '1.4 Maghrib',
      columns: 7,
      rows: 18,
      startingSutrahs: 2,
      urgencySeconds: 50,
      shoeRackChoices: 9,
    ),
    StageConfig(
      id: '1.5',
      name: '1.5 Isha',
      columns: 7,
      rows: 20,
      startingSutrahs: 3,
      urgencySeconds: 55,
      shoeRackChoices: 10,
    ),
    StageConfig(
      id: '1.6',
      name: "1.6 Jumu'ah",
      columns: 9,
      rows: 24,
      startingSutrahs: 3,
      urgencySeconds: 60,
      urgencyLabelStart: "Jumu'ah crowd — Mom's calling...",
      urgencyLabelMid: 'Missed call (2) — Dad double-parked!',
      urgencyLabelLate: "Dad's double-parked — hurry with adab!",
      shoeRackChoices: 12,
    ),
  ];

  static const List<AdabCard> codexCards = [
    AdabCard(
      id: 'first_sutrah',
      title: 'Placing a Sutrah',
      lesson: 'A sutrah defines a respectful boundary in front of a praying worshipper.',
      citation: 'Sahih al-Bukhari & Sahih Muslim',
      category: 'Sutrah & Sightlines',
    ),
    AdabCard(
      id: 'sutrah_2nd_bump',
      title: 'Respecting Prayer Space',
      lesson: 'Avoid crossing directly in front of someone who is praying; take an open aisle instead.',
      citation: 'Sahih al-Bukhari 509 & Sahih Muslim 505',
      category: 'Adab in the Masjid',
    ),
    AdabCard(
      id: 'sabr_taslim',
      title: 'Calmness & Sabr',
      lesson: 'Patience in the masjid preserves sakinah and keeps movement calm and unhurried.',
      citation: 'Sahih al-Bukhari & Sahih Muslim',
      category: 'Sakinah & Sabr',
    ),
  ];

  static SutrahGameState buildStageState(
      StageConfig stage, {
        int seed = 42,
        Set<String>? existingUnlocks,
      }) {
    final rng = Random(seed);
    final startPos = GridPos(stage.columns ~/ 2, stage.rows - 2);
    final pillars = <GridPos>{};
    final dhikrTiles = <GridPos>{};
    final seatedShoulders = <GridPos>{};
    final npcs = <WorshipperNpc>[];

    if (stage.columns >= 7) {
      pillars.add(GridPos(1, stage.rows ~/ 2));
      pillars.add(GridPos(stage.columns - 2, stage.rows ~/ 2));
    }

    for (var y = 3; y < stage.rows - 3; y += 3) {
      final col = rng.nextInt(stage.columns);
      final archetype = y % 6 == 0
          ? NpcArchetype.longNafl
          : (stage.id == '1.5' || stage.id == '1.6') && y % 9 == 0
          ? NpcArchetype.seatedElder
          : NpcArchetype.quickSunnah;

      npcs.add(
        WorshipperNpc(
          id: 'npc_${col}_$y',
          archetype: archetype,
          position: GridPos(col, y),
          cycleElapsed: rng.nextDouble() * 6.0,
          hasBuiltInBarrier: archetype == NpcArchetype.seatedElder ||
              pillars.contains(GridPos(col, y - 1)),
        ),
      );

      final dhikrX = (col + 1) % stage.columns;
      dhikrTiles.add(GridPos(dhikrX, y + 1));
    }

    // Add a couple of seated shoulder markers in back rows for Phase 1
    if (stage.rows >= 12) {
      seatedShoulders.add(GridPos(0, stage.rows - 3));
      seatedShoulders.add(GridPos(stage.columns - 1, stage.rows - 3));
    }

    final matchSlot = rng.nextInt(stage.shoeRackChoices);
    final uncleSlot = (matchSlot + 1) % stage.shoeRackChoices;
    final shoes = List.generate(stage.shoeRackChoices, (i) {
      if (i == matchSlot) {
        return ShoeOption(
          index: i,
          label: 'Your Pair',
          colorHex: 0xFFDFAD4E,
          isEquippedMatch: true,
        );
      }
      if (i == uncleSlot) {
        return ShoeOption(
          index: i,
          label: "Uncle's Loafers",
          colorHex: 0xFFB55849,
          isEquippedMatch: false,
          isUncleLoafer: true,
        );
      }
      return ShoeOption(
        index: i,
        label: 'Decoy #${i + 1}',
        colorHex: 0xFFCD7D42,
        isEquippedMatch: false,
      );
    });

    return SutrahGameState(
      stage: stage,
      phase: GamePhase.fillTheGap,
      playerPos: startPos,
      previousPos: startPos,
      sutrahsRemaining: stage.startingSutrahs,
      urgencyRemaining: stage.urgencySeconds,
      pillars: pillars,
      dhikrTiles: dhikrTiles,
      seatedShoulderTiles: seatedShoulders,
      npcs: npcs,
      shoeRackOptions: shoes,
      unlockedCardIds: {...?existingUnlocks},
    );
  }
}