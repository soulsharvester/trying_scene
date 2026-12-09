import 'dart:collection';
import '../models/grid_types.dart';
import '../models/worshipper_npc.dart';

/// Pure Dart BFS validator guaranteeing at least one valid route exists
/// through open aisles, clearable sightlines, or available Sutrah charges.
class BfsPathValidator {
  static bool hasValidPath({
    required int columns,
    required int rows,
    required GridPos start,
    required GridPos goal,
    required Set<GridPos> pillars,
    required Set<GridPos> placedSutrahs,
    required List<WorshipperNpc> npcs,
    required int availableSutrahs,
  }) {
    final visited = <GridPos>{};
    final queue = Queue<GridPos>()..add(start);
    visited.add(start);

    const dirs = [
      GridPos(0, -1),
      GridPos(0, 1),
      GridPos(-1, 0),
      GridPos(1, 0),
    ];

    while (queue.isNotEmpty) {
      final current = queue.removeFirst();
      if (current == goal) return true;

      for (final d in dirs) {
        final next = GridPos(current.x + d.x, current.y + d.y);
        if (next.x < 0 || next.x >= columns || next.y < 0 || next.y >= rows) {
          continue;
        }
        if (visited.contains(next) || pillars.contains(next)) continue;

        final blockedByNpc = npcs.any((npc) {
          if (npc.position == next) return true;
          if (!npc.isPraying) return false;
          if (next == npc.sujudTile) return true;
          if (next == npc.bufferTile &&
              !npc.isBufferCleared &&
              !placedSutrahs.contains(npc.sujudTile) &&
              availableSutrahs <= 0) {
            return true;
          }
          return false;
        });

        if (!blockedByNpc) {
          visited.add(next);
          queue.add(next);
        }
      }
    }
    return false;
  }
}