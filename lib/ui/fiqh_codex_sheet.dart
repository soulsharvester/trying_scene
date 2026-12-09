import 'package:flutter/material.dart';
import '../game_core/data/campaign_stages.dart';
import '../scene_3d/palette/sutrah_palette.dart';

class FiqhCodexSheet extends StatelessWidget {
  final Set<String> unlockedIds;
  final GlobalKey _shareCardKey = GlobalKey();

  FiqhCodexSheet({super.key, required this.unlockedIds});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: SutrahPalette.sunlitIvory,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Fiqh Codex & Adab Cards',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: SutrahPalette.masjidEmerald,
            ),
          ),
          const SizedBox(height: 12),
          ...CampaignStages.codexCards.map((card) {
            final unlocked = unlockedIds.contains(card.id);
            return Card(
              color: unlocked ? SutrahPalette.masjidEmerald : Colors.grey.shade300,
              child: ListTile(
                title: Text(
                  unlocked ? card.title : '${card.title} (Locked)',
                  style: TextStyle(
                    color: unlocked ? SutrahPalette.siraajGold : Colors.black54,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  unlocked ? '${card.lesson}\n${card.citation}' : 'Play to unlock in-run.',
                  style: TextStyle(
                    color: unlocked ? SutrahPalette.sunlitIvory : Colors.black45,
                    fontSize: 12,
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 10),
          RepaintBoundary(
            key: _shareCardKey,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: SutrahPalette.masjidEmerald,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'SUTRAH • Siraaj Studio — Adab Unlocked: ${unlockedIds.length} Cards',
                textAlign: TextAlign.center,
                style: const TextStyle(color: SutrahPalette.siraajGold, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}