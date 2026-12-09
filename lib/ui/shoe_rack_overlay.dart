import 'package:flutter/material.dart';
import '../game_core/models/game_state.dart';
import '../scene_3d/palette/sutrah_palette.dart';

class ShoeRackFinaleOverlay extends StatelessWidget {
  final List<ShoeOption> options;
  final ValueChanged<int> onSelectShoe;

  const ShoeRackFinaleOverlay({
    super.key,
    required this.options,
    required this.onSelectShoe,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black54,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: SutrahPalette.sunlitIvory,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: SutrahPalette.siraajGold, width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'SHOE RACK FINALE',
              style: TextStyle(
                color: SutrahPalette.masjidEmerald,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Tap your matching shoes before your ride leaves!',
              style: TextStyle(color: SutrahPalette.masjidEmerald, fontSize: 13),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: options.map((opt) {
                return InkWell(
                  onTap: () => onSelectShoe(opt.index),
                  child: Container(
                    width: 86,
                    height: 76,
                    decoration: BoxDecoration(
                      color: Color(opt.colorHex).withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Color(opt.colorHex), width: 2),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.directions_walk, color: Color(opt.colorHex), size: 28),
                        const SizedBox(height: 4),
                        Text(
                          opt.label,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}