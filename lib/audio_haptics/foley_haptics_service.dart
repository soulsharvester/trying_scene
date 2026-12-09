import 'package:flutter/services.dart';
import '../../game_core/simulation/sutrah_engine.dart';

abstract class FoleyHapticsService {
  Future<void> playEvent(EngineEvent event);
}

/// Instrument-free haptic & audio cue dispatcher.
/// Hook your low-latency Foley audio player (e.g. flutter_soloud / audioplayers)
/// into each branch while keeping musical instruments excluded[cite: 4, 2].
class DefaultFoleyHapticsService implements FoleyHapticsService {
  @override
  Future<void> playEvent(EngineEvent event) async {
    switch (event) {
      case EngineEvent.stepped:
      // Soft muffled wool footstep + light micro-tick
        await HapticFeedback.selectionClick();
      case EngineEvent.sutrahPlaced:
      // Warm hollow carved-wood "clack!" + crisp medium thump
        await HapticFeedback.mediumImpact();
      case EngineEvent.sabrBonus:
      // Gentle warm glass shimmer + serene ascending vocal hum + double celebratory tap
        await HapticFeedback.lightImpact();
        await Future<void>.delayed(const Duration(milliseconds: 90));
        await HapticFeedback.lightImpact();
      case EngineEvent.dhikrTick:
      // Tactile wooden tasbih bead click + 3 rhythmic light pulses
        for (var i = 0; i < 3; i++) {
          await HapticFeedback.selectionClick();
          await Future<void>.delayed(const Duration(milliseconds: 80));
        }
      case EngineEvent.gentleBump:
      case EngineEvent.shoulderBounce:
        await HapticFeedback.mediumImpact();
      case EngineEvent.instantLossSecondBump:
      case EngineEvent.urgencyExpired:
      case EngineEvent.uncleLoaferPenalty:
        await HapticFeedback.heavyImpact();
      case EngineEvent.snoozed:
      // Comedic muffled phone-in-pocket buzz
        await HapticFeedback.vibrate();
      case EngineEvent.phaseTransitionStarted:
      case EngineEvent.enteredShoeRack:
      case EngineEvent.shoeMatched:
      case EngineEvent.victory:
        await HapticFeedback.lightImpact();
    }
  }
}