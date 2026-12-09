import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../audio_haptics/foley_haptics_service.dart';
import '../game_core/data/campaign_stages.dart';
import '../game_core/models/game_state.dart';
import '../game_core/models/grid_types.dart';
import '../game_core/simulation/sutrah_engine.dart';
import '../scene_3d/widgets/sutrah_scene_view.dart';
import 'fiqh_codex_sheet.dart';
import 'hud_overlay.dart';
import 'shoe_rack_overlay.dart';

class SutrahGameScreen extends StatefulWidget {
  final StageConfig initialStage;
  final FoleyHapticsService audioHaptics;

  SutrahGameScreen({
    super.key,
    StageConfig? initialStage,
    FoleyHapticsService? audioHaptics,
  })  : initialStage = initialStage ?? CampaignStages.world1Stages.first,
        audioHaptics = audioHaptics ?? DefaultFoleyHapticsService();

  @override
  State<SutrahGameScreen> createState() => _SutrahGameScreenState();
}

class _SutrahGameScreenState extends State<SutrahGameScreen>
    with SingleTickerProviderStateMixin {
  late SutrahEngine _engine;
  late final Ticker _ticker;
  Duration? _lastTick;
  Offset? _dragStart;
  int _renderRevision = 0;

  @override
  void initState() {
    super.initState();
    _loadStage(widget.initialStage, isInitialLoad: true);
    _ticker = createTicker(_onTick)..start();
  }

  void _loadStage(StageConfig stage, {bool isInitialLoad = false}) {
    final prevUnlocks =
    isInitialLoad ? <String>{} : _engine.state.unlockedCardIds;
    _engine = SutrahEngine(
      CampaignStages.buildStageState(stage, existingUnlocks: prevUnlocks),
    );
    _renderRevision++;
  }

  void _onTick(Duration elapsed) {
    final prev = _lastTick;
    _lastTick = elapsed;
    if (prev == null) return;

    final dt = (elapsed - prev).inMicroseconds / 1000000.0;
    final res = _engine.tick(dt);
    for (final ev in res.events) {
      widget.audioHaptics.playEvent(ev);
    }
    if (mounted) {
      setState(() => _renderRevision++);
    }
  }

  void _handlePlaceSutrah() {
    final state = _engine.state;
    final target = GridPos(state.playerPos.x, state.playerPos.y - 1);
    final events = _engine.placeSutrahAt(target);
    for (final ev in events) {
      widget.audioHaptics.playEvent(ev);
    }
    setState(() => _renderRevision++);
  }

  void _handleSnooze() {
    final events = _engine.useSnooze();
    for (final ev in events) {
      widget.audioHaptics.playEvent(ev);
    }
    setState(() => _renderRevision++);
  }

  void _handleSelectShoe(int index) {
    final events = _engine.selectShoe(index);
    for (final ev in events) {
      widget.audioHaptics.playEvent(ev);
    }
    setState(() => _renderRevision++);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = _engine.state;
    return Scaffold(
      body: Stack(
        children: [
          // Tap anywhere ahead to step; swipe left/right/back for lateral/polite hop
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _engine.queueMove(MoveDirection.forward),
            onPanStart: (details) => _dragStart = details.localPosition,
            onPanEnd: (details) {
              final start = _dragStart;
              _dragStart = null;
              if (start == null) return;
              final delta = details.localPosition - start;
              if (delta.distance < 24) {
                _engine.queueMove(MoveDirection.forward);
                return;
              }
              if (delta.dx.abs() > delta.dy.abs()) {
                _engine.queueMove(
                  delta.dx < 0 ? MoveDirection.left : MoveDirection.right,
                );
              } else if (delta.dy > 0) {
                _engine.queueMove(MoveDirection.back);
              } else {
                _engine.queueMove(MoveDirection.forward);
              }
            },
            child: Sutrah3DViewport(
              gameState: state,
              revision: _renderRevision,
            ),
          ),
          SutrahHudOverlay(
            state: state,
            onPlaceSutrah: _handlePlaceSutrah,
            onUseSnooze: _handleSnooze,
            onOpenCodex: () {
              showModalBottomSheet<void>(
                context: context,
                builder: (_) => FiqhCodexSheet(unlockedIds: state.unlockedCardIds),
              );
            },
          ),
          if (state.phase == GamePhase.shoeRackFinale)
            ShoeRackFinaleOverlay(
              options: state.shoeRackOptions,
              onSelectShoe: _handleSelectShoe,
            ),
          if (state.phase == GamePhase.gameOver || state.phase == GamePhase.victory)
            _EndRunDialog(
              state: state,
              onRetry: () => setState(() => _loadStage(state.stage)),
              onSecondChance: () => setState(
                    () => _engine.applySecondChance(viaAdOrDirhams: true),
              ),
            ),
        ],
      ),
    );
  }
}

class _EndRunDialog extends StatelessWidget {
  final SutrahGameState state;
  final VoidCallback onRetry;
  final VoidCallback onSecondChance;

  const _EndRunDialog({
    required this.state,
    required this.onRetry,
    required this.onSecondChance,
  });

  @override
  Widget build(BuildContext context) {
    final won = state.phase == GamePhase.victory;
    return Container(
      color: Colors.black54,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                won ? 'MashaAllah — Run Complete!' : 'Run Ended',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(state.statusBanner, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text('Adab Score: ${state.adabScore} • Sabr: ${state.sabrBonuses}'),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                children: [
                  if (!won && !state.secondChanceUsed)
                    ElevatedButton(
                      onPressed: onSecondChance,
                      child: const Text('Second Chance (+1 Heart / +10s)'),
                    ),
                  FilledButton(
                    onPressed: onRetry,
                    child: const Text('Play Again'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}