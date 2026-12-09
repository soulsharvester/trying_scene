import 'package:flutter/material.dart';
import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart' as vm;
import '../../game_core/models/game_state.dart';
import '../../game_core/models/grid_types.dart';
import '../palette/sutrah_palette.dart';

class MasjidHallBuilder {
  final Scene scene;
  final Node _root = Node();

  MasjidHallBuilder(this.scene) {
    scene.add(_root);
  }

  PhysicallyBasedMaterial _pbrMaterial(
      Color color, {
        required double roughness,
        required double metallic,
      }) {
    return PhysicallyBasedMaterial()
      ..baseColorFactor = vm.Vector4(
        color.r,
        color.g,
        color.b,
        color.a,
      )
      ..roughnessFactor = roughness
      ..metallicFactor = metallic;
  }

  void rebuildFromState(SutrahGameState state) {
    for (final child in List<Node>.from(_root.children)) {
      _root.remove(child);
    }

    final tileSize = state.stage.tileSizeMeters;

    // 1. Carpet grid tiles & golden sightline / Dhikr markers
    for (var y = 0; y < state.stage.rows; y++) {
      for (var x = 0; x < state.stage.columns; x++) {
        final pos = GridPos(x, y);
        final isSightline = state.npcs.any(
              (npc) =>
          npc.isPraying &&
              (pos == npc.sujudTile ||
                  (pos == npc.bufferTile && !npc.isBufferCleared)),
        );
        final isClearedBuffer = state.npcs.any(
              (npc) => npc.isPraying && pos == npc.bufferTile && npc.isBufferCleared,
        );
        final isDhikr = state.dhikrTiles.contains(pos);

        Color tileColor = (x + y).isEven
            ? SutrahPalette.masjidEmerald
            : SutrahPalette.emeraldBounce;
        double height = 0.06;

        if (isSightline) {
          tileColor = SutrahPalette.siraajGold;
          height = 0.09;
        } else if (isClearedBuffer) {
          tileColor = const Color(0xFF2E8B6E);
          height = 0.08;
        } else if (isDhikr) {
          tileColor = SutrahPalette.siraajAmber;
          height = 0.09;
        }

        final tileNode = Node(
          mesh: Mesh(
            CuboidGeometry(vm.Vector3(tileSize * 0.94, height, tileSize * 0.94)),
            _pbrMaterial(
              tileColor,
              roughness: SutrahPalette.clothRoughness,
              metallic: 0.0,
            ),
          ),
        )..localTransform = vm.Matrix4.translation(
          vm.Vector3(x * tileSize, height * 0.5, y * tileSize),
        );
        _root.add(tileNode);
      }
    }

    // 2. Pillars
    for (final p in state.pillars) {
      final pillar = Node(
        mesh: Mesh(
          CuboidGeometry(vm.Vector3(0.65, 2.4, 0.65)),
          _pbrMaterial(
            SutrahPalette.sunlitIvory,
            roughness: SutrahPalette.woodRoughness,
            metallic: 0.0,
          ),
        ),
      )..localTransform = vm.Matrix4.translation(
        vm.Vector3(p.x * tileSize, 1.2, p.y * tileSize),
      );
      _root.add(pillar);
    }

    // 3. Placed Sutrahs
    for (final s in state.placedSutrahs) {
      final sutrah = Node(
        mesh: Mesh(
          CuboidGeometry(vm.Vector3(0.82, 0.72, 0.14)),
          _pbrMaterial(
            SutrahPalette.siraajAmber,
            roughness: SutrahPalette.woodRoughness,
            metallic: 0.0,
          ),
        ),
      )..localTransform = vm.Matrix4.translation(
        vm.Vector3(s.x * tileSize, 0.42, s.y * tileSize),
      );
      _root.add(sutrah);
    }

    // 4. Praying / Aisle NPCs with dignified posture heights
    for (final npc in state.npcs) {
      final height = switch (npc.posture) {
        PrayerPosture.sujud => 0.48,
        PrayerPosture.ruku => 0.85,
        PrayerPosture.tashahhud => 0.75,
        PrayerPosture.qiyam || PrayerPosture.salam => 1.35,
      };
      final npcColor = npc.hasAmberHalo
          ? SutrahPalette.warmTerracotta
          : SutrahPalette.sunlitIvory;

      final npcNode = Node(
        mesh: Mesh(
          CuboidGeometry(vm.Vector3(0.56, height, 0.52)),
          _pbrMaterial(
            npcColor,
            roughness: SutrahPalette.clothRoughness,
            metallic: 0.0,
          ),
        ),
      )..localTransform = vm.Matrix4.translation(
        vm.Vector3(
          npc.position.x * tileSize,
          0.06 + height * 0.5,
          npc.position.y * tileSize,
        ),
      );
      _root.add(npcNode);
    }

    // 5. Player Character with 0.14s interpolated hop & arc
    final t = state.stage.lerpHop(state.hopProgress);
    final interpX =
        state.previousPos.x + (state.playerPos.x - state.previousPos.x) * t;
    final interpY =
        state.previousPos.y + (state.playerPos.y - state.previousPos.y) * t;
    final hopArcY = state.isHopping ? (4 * t * (1 - t) * 0.24) : 0.0;

    final playerNode = Node(
      mesh: Mesh(
        CuboidGeometry(vm.Vector3(0.58, 1.35, 0.58)),
        _pbrMaterial(
          SutrahPalette.siraajGold,
          roughness: SutrahPalette.clothRoughness,
          metallic: 0.0,
        ),
      ),
    )..localTransform = vm.Matrix4.translation(
      vm.Vector3(
        interpX * tileSize,
        0.06 + 0.675 + hopArcY,
        interpY * tileSize,
      ),
    );
    _root.add(playerNode);
  }
}