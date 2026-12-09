import 'dart:math' as math;
import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart' as vm;
import '../../game_core/models/game_state.dart';
import '../../game_core/models/grid_types.dart';

class SutrahCameraController {
  static double _degToRad(double degrees) => degrees * math.pi / 180.0;

  PerspectiveCamera computeCamera(SutrahGameState state, double elapsedSeconds) {
    final centerX = (state.stage.columns - 1) * 0.5 * state.stage.tileSizeMeters;
    final t = state.stage.lerpHop(state.hopProgress);
    final playerX =
        (state.previousPos.x + (state.playerPos.x - state.previousPos.x) * t) *
            state.stage.tileSizeMeters;
    final playerY =
        (state.previousPos.y + (state.playerPos.y - state.previousPos.y) * t) *
            state.stage.tileSizeMeters;

    final focusX = playerX * 0.65 + centerX * 0.35;

    if (state.phase == GamePhase.shoeRackFinale) {
      return PerspectiveCamera(
        position: vm.Vector3(centerX, 2.6, (state.stage.rows + 2.5)),
        target: vm.Vector3(centerX, 0.8, state.stage.rows - 0.5),
        fovRadiansY: _degToRad(50),
      );
    }

    if (state.phase == GamePhase.transition) {
      final flipProgress =
      (state.transitionTimer / 1.5).clamp(0.0, 1.0);
      final angle = flipProgress * math.pi;
      const radius = 6.5;
      return PerspectiveCamera(
        position: vm.Vector3(
          focusX + math.sin(angle) * 2.0,
          5.2,
          playerY + math.cos(angle) * radius,
        ),
        target: vm.Vector3(focusX, 0.7, playerY - 2.0),
        fovRadiansY: _degToRad(52),
      );
    }

    if (state.phase == GamePhase.respectfulExit) {
      // Elevated 180° Qibla-to-Exit tactical view: worshippers face downward toward player
      return PerspectiveCamera(
        position: vm.Vector3(focusX, 6.8, playerY + 5.6),
        target: vm.Vector3(focusX, 0.6, playerY - 2.4),
        fovRadiansY: _degToRad(50),
      );
    }

    // Phase 1: Fill the Gap — dynamic 3/4 behind-the-back sprint angle
    return PerspectiveCamera(
      position: vm.Vector3(focusX, 5.4, playerY + 5.2),
      target: vm.Vector3(focusX, 0.7, playerY - 2.6),
      fovRadiansY: _degToRad(54),
    );
  }
}