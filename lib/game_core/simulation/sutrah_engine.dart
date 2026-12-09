import '../models/game_state.dart';
import '../models/grid_types.dart';
import '../models/worshipper_npc.dart';

enum EngineEvent {
  stepped,
  sutrahPlaced,
  sabrBonus,
  dhikrTick,
  gentleBump,
  instantLossSecondBump,
  shoulderBounce,
  snoozed,
  phaseTransitionStarted,
  enteredShoeRack,
  shoeMatched,
  uncleLoaferPenalty,
  urgencyExpired,
  victory,
}

class StepResult {
  final List<EngineEvent> events;
  const StepResult(this.events);
}

class SutrahEngine {
  static const double hopDurationSeconds = 0.14;
  static const double inputBufferSeconds = 0.10;
  static const double transitionDurationSeconds = 1.5;
  static const double dhikrHoldRequiredSeconds = 1.5;

  MoveDirection? _bufferedDirection;
  double _bufferTimer = 0.0;
  bool _hasMovedSinceLastTick = false;

  final SutrahGameState state;

  SutrahEngine(this.state);

  void queueMove(MoveDirection direction) {
    if (state.phase == GamePhase.transition ||
        state.phase == GamePhase.shoeRackFinale ||
        state.phase == GamePhase.victory ||
        state.phase == GamePhase.gameOver) {
      return;
    }

    if (!state.isHopping) {
      _executeMove(direction);
    } else {
      _bufferedDirection = direction;
      _bufferTimer = inputBufferSeconds;
    }
  }

  StepResult tick(double dt) {
    final events = <EngineEvent>[];

    if (state.phase == GamePhase.victory || state.phase == GamePhase.gameOver) {
      return StepResult(events);
    }

    // 1.5s Serene Transition between Phase 1 and Phase 2
    if (state.phase == GamePhase.transition) {
      state.transitionTimer += dt;
      if (state.transitionTimer >= transitionDurationSeconds) {
        state.phase = GamePhase.respectfulExit;
        state.transitionTimer = 0.0;
        state.statusBanner = 'Exit with adab — watch prayer sightlines!';
      }
      return StepResult(events);
    }

    // Hop interpolation
    if (state.isHopping) {
      state.hopProgress += dt / hopDurationSeconds;
      if (state.hopProgress >= 1.0) {
        state.hopProgress = 1.0;
        state.isHopping = false;
        if (_bufferedDirection != null && _bufferTimer > 0) {
          final nextDir = _bufferedDirection!;
          _bufferedDirection = null;
          _bufferTimer = 0.0;
          events.addAll(_executeMove(nextDir));
        }
      }
    }

    if (_bufferTimer > 0) {
      _bufferTimer = (_bufferTimer - dt).clamp(0.0, inputBufferSeconds);
      if (_bufferTimer == 0) _bufferedDirection = null;
    }

    // Update NPC posture cycles & Sabr bonus on Taslim when waiting politely nearby
    for (final npc in state.npcs) {
      final completedTaslim = npc.advance(dt);
      if (completedTaslim && npc.archetype == NpcArchetype.quickSunnah) {
        final dist = (npc.position.x - state.playerPos.x).abs() +
            (npc.position.y - state.playerPos.y).abs();
        if (dist <= 2) {
          state.sabrBonuses += 1;
          state.adabScore += (150 * state.dhikrMultiplier).round();
          state.adabXp += 35;
          state.statusBanner = 'Taslim! +150 Sabr Bonus';
          events.add(EngineEvent.sabrBonus);
        }
      }
    }

    // Hold-still on glowing Dhikr tile (1.5s)
    if (state.phase == GamePhase.respectfulExit &&
        state.dhikrTiles.contains(state.playerPos) &&
        !state.isHopping &&
        !_hasMovedSinceLastTick) {
      state.dhikrHoldTimer += dt;
      if (state.dhikrHoldTimer >= dhikrHoldRequiredSeconds) {
        state.dhikrHoldTimer = 0.0;
        state.dhikrMultiplier += 0.5;
        state.urgencyRemaining += 3.0;
        state.adabScore += (200 * state.dhikrMultiplier).round();
        state.statusBanner =
        'SubhanAllah / Alhamdulillah — ${state.dhikrMultiplier.toStringAsFixed(1)}x Adab!';
        events.add(EngineEvent.dhikrTick);
      }
    } else {
      state.dhikrHoldTimer = 0.0;
    }

    // Urgency escalation during Phase 2
    if (state.phase == GamePhase.respectfulExit) {
      final slowFactor =
      state.dhikrTiles.contains(state.playerPos) ? 0.5 : 1.0;
      state.urgencyRemaining -= dt * slowFactor;
      _updateUrgencyBanner();

      if (state.urgencyRemaining <= 0) {
        state.urgencyRemaining = 0;
        state.phase = GamePhase.gameOver;
        state.statusBanner = 'Out of time — head back sooner next run!';
        events.add(EngineEvent.urgencyExpired);
      }
    }

    _hasMovedSinceLastTick = false;
    return StepResult(events);
  }

  List<EngineEvent> _executeMove(MoveDirection dir) {
    final events = <EngineEvent>[];
    final phase2 = state.phase == GamePhase.respectfulExit;
    final candidate = state.playerPos.step(dir, phase2Inverted: phase2);

    if (candidate.x < 0 ||
        candidate.x >= state.stage.columns ||
        candidate.y < 0 ||
        candidate.y >= state.stage.rows) {
      return events;
    }

    if (state.pillars.contains(candidate)) {
      return events;
    }

    // Phase 1 seated shoulder check
    if (state.phase == GamePhase.fillTheGap &&
        state.seatedShoulderTiles.contains(candidate)) {
      _applyHeartLoss(
        reason: 'Use the open aisle instead of stepping past seated shoulders!',
        event: EngineEvent.shoulderBounce,
        events: events,
      );
      return events;
    }

    // Check worshipping NPC sightlines & collisions
    for (final npc in state.npcs) {
      if (npc.blocksTile(candidate)) {
        npc.sightlineBumps += 1;
        npc.hasAmberHalo = true;

        if (npc.sightlineBumps >= 2) {
          state.adabHearts = 0;
          state.phase = GamePhase.gameOver;
          state.lastUnlockedCardId = 'sutrah_2nd_bump';
          state.unlockedCardIds.add('sutrah_2nd_bump');
          state.statusBanner = '2nd bump on the same worshipper — Adab Card unlocked!';
          events.add(EngineEvent.instantLossSecondBump);
          return events;
        }

        _applyHeartLoss(
          reason: 'Polite step-back — respect the praying worshipper’s sightline.',
          event: EngineEvent.gentleBump,
          events: events,
        );
        return events;
      }
    }

    state.previousPos = state.playerPos;
    state.playerPos = candidate;
    state.hopProgress = 0.0;
    state.isHopping = true;
    state.dhikrHoldTimer = 0.0;
    _hasMovedSinceLastTick = true;
    state.adabScore += (10 * state.dhikrMultiplier).round();
    events.add(EngineEvent.stepped);

    // Phase 1 -> Phase 2 transition when reaching front rows (y <= 1)
    if (state.phase == GamePhase.fillTheGap && state.playerPos.y <= 1) {
      final rowBonus = (2 - state.playerPos.y) * 100;
      state.adabScore += rowBonus;
      state.phase = GamePhase.transition;
      state.transitionTimer = 0.0;
      state.statusBanner = 'Front row reached! Turning calmly toward the exit...';
      events.add(EngineEvent.phaseTransitionStarted);
    } else if (state.phase == GamePhase.respectfulExit &&
        state.playerPos.y >= state.stage.rows - 1) {
      // Reached arch exit -> Shoe Rack Finale
      state.phase = GamePhase.shoeRackFinale;
      state.statusBanner = 'Spot your matching shoes on the rack!';
      events.add(EngineEvent.enteredShoeRack);
    }

    return events;
  }

  /// Places a Sutrah on the front edge of (x, y - 1) (or a target tile),
  /// clearing (x, y - 2) into a safe walkway.
  List<EngineEvent> placeSutrahAt(GridPos target) {
    final events = <EngineEvent>[];
    if (state.sutrahsRemaining <= 0 || state.placedSutrahs.contains(target)) {
      return events;
    }

    state.sutrahsRemaining -= 1;
    state.placedSutrahs.add(target);
    state.adabScore += (75 * state.dhikrMultiplier).round();
    state.adabXp += 25;
    state.unlockedCardIds.add('first_sutrah');
    state.statusBanner = 'Sutrah placed — sightline buffer cleared!';
    events.add(EngineEvent.sutrahPlaced);

    for (final npc in state.npcs) {
      if (npc.isPraying && npc.sujudTile == target) {
        npc.hasSutrahInFront = true;
      }
    }
    return events;
  }

  List<EngineEvent> useSnooze() {
    final events = <EngineEvent>[];
    if (state.snoozeCharges <= 0) return events;
    state.snoozeCharges -= 1;
    state.urgencyRemaining += 8.0;
    state.statusBanner = '"On My Way!" (+8s)';
    events.add(EngineEvent.snoozed);
    return events;
  }

  List<EngineEvent> selectShoe(int optionIndex) {
    final events = <EngineEvent>[];
    if (state.phase != GamePhase.shoeRackFinale) return events;
    final match = state.shoeRackOptions.where((o) => o.index == optionIndex).firstOrNull;
    if (match == null) return events;

    if (match.isEquippedMatch) {
      final timeBonus = (state.urgencyRemaining * 25).round();
      state.adabScore += 250 + timeBonus;
      state.dirhamsEarned += 35;
      state.adabXp += 80;
      state.phase = GamePhase.victory;
      state.statusBanner = 'Shoes matched! Ready for the ride home.';
      events.add(EngineEvent.shoeMatched);
      events.add(EngineEvent.victory);
    } else {
      state.urgencyRemaining = (state.urgencyRemaining - 2.0).clamp(0.0, 999.0);
      state.statusBanner = match.isUncleLoafer
          ? "Oops, Uncle's loafers! (-2s)"
          : 'Not your pair — look closely! (-2s)';
      events.add(EngineEvent.uncleLoaferPenalty);
      if (state.urgencyRemaining <= 0) {
        state.phase = GamePhase.gameOver;
        events.add(EngineEvent.urgencyExpired);
      }
    }
    return events;
  }

  void applySecondChance({required bool viaAdOrDirhams}) {
    if (state.secondChanceUsed || !viaAdOrDirhams) return;
    state.secondChanceUsed = true;
    state.adabHearts = 1;
    state.urgencyRemaining += 10.0;
    state.phase = GamePhase.respectfulExit;
    state.statusBanner = 'Second chance granted — +1 Heart & +10s!';
  }

  void _applyHeartLoss({
    required String reason,
    required EngineEvent event,
    required List<EngineEvent> events,
  }) {
    state.adabHearts -= 1;
    state.statusBanner = reason;
    events.add(event);
    if (state.adabHearts <= 0) {
      state.adabHearts = 0;
      state.phase = GamePhase.gameOver;
    }
  }

  void _updateUrgencyBanner() {
    if (state.urgencyRemaining > 18) {
      state.statusBanner = state.stage.urgencyLabelStart;
    } else if (state.urgencyRemaining > 8) {
      state.statusBanner = state.stage.urgencyLabelMid;
    } else {
      state.statusBanner = state.stage.urgencyLabelLate;
    }
  }
}