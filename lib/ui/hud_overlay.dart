import 'package:flutter/material.dart';
import '../game_core/models/game_state.dart';
import '../scene_3d/palette/sutrah_palette.dart';

class SutrahHudOverlay extends StatelessWidget {
  final SutrahGameState state;
  final VoidCallback onPlaceSutrah;
  final VoidCallback onUseSnooze;
  final VoidCallback onOpenCodex;

  const SutrahHudOverlay({
    super.key,
    required this.state,
    required this.onPlaceSutrah,
    required this.onUseSnooze,
    required this.onOpenCodex,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // Top bar: Hearts, Urgency banner, Adab Score & Codex
            Row(
              children: [
                _HeartsBadge(hearts: state.adabHearts, max: state.maxHearts),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: SutrahPalette.masjidEmerald.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: SutrahPalette.siraajGold),
                    ),
                    child: Text(
                      '${state.statusBanner}  •  ${state.urgencyRemaining.toStringAsFixed(1)}s',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: SutrahPalette.sunlitIvory,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: onOpenCodex,
                  icon: const Icon(Icons.menu_book_rounded),
                  tooltip: 'Fiqh Codex',
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _Pill(
                  label:
                  'Score ${state.adabScore} (${state.dhikrMultiplier.toStringAsFixed(1)}x)',
                ),
                _Pill(
                  label: '${state.stage.name} • Lv.${state.adabRank} ${state.adabRankTitle}',
                ),
              ],
            ),
            const Spacer(),
            // Bottom-right Power-Up Dock ([1] Sutrah, [2] On My Way! Snooze)
            Align(
              alignment: Alignment.bottomRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _PowerUpButton(
                    label: 'Sutrah (${state.sutrahsRemaining})',
                    icon: Icons.shield_outlined,
                    enabled: state.sutrahsRemaining > 0,
                    onTap: onPlaceSutrah,
                  ),
                  const SizedBox(width: 10),
                  _PowerUpButton(
                    label: 'On My Way! (${state.snoozeCharges})',
                    icon: Icons.snooze,
                    enabled: state.snoozeCharges > 0,
                    onTap: onUseSnooze,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeartsBadge extends StatelessWidget {
  final int hearts;
  final int max;
  const _HeartsBadge({required this.hearts, required this.max});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: SutrahPalette.masjidEmerald.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
          max,
              (i) => Icon(
            i < hearts ? Icons.favorite : Icons.favorite_border,
            color: i < hearts ? SutrahPalette.warmTerracotta : SutrahPalette.sunlitIvory,
            size: 18,
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  const _Pill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: SutrahPalette.masjidEmerald.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(color: SutrahPalette.sunlitIvory, fontSize: 12),
      ),
    );
  }
}

class _PowerUpButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _PowerUpButton({
    required this.label,
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: enabled ? onTap : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: SutrahPalette.siraajGold,
        foregroundColor: SutrahPalette.masjidEmerald,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      icon: Icon(icon, size: 18),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }
}