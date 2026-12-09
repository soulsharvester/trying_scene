import 'dart:ui';

/// Master Color System & warm bounce constants from the SUTRAH Style Bible[cite: 4, 3].
abstract final class SutrahPalette {
  static const Color masjidEmerald = Color(0xFF0F4C3A);
  static const Color siraajGold = Color(0xFFDFAD4E);
  static const Color siraajAmber = Color(0xFFCD7D42);
  static const Color warmTerracotta = Color(0xFFB55849);
  static const Color sunlitIvory = Color(0xFFFAF7F0);

  // Warm emerald/gold ambient bounce tints (no pure black shadows)
  static const Color emeraldBounce = Color(0xFF1E5C4B);
  static const Color goldBounce = Color(0xFFFFF0CC);

  // PBR roughness & metallic guidelines[cite: 3]
  static const double clothRoughness = 0.80; // 0.72–0.88, metallic 0.0
  static const double woodRoughness = 0.44; // 0.38–0.50, metallic 0.0
  static const double brassRoughness = 0.32; // 0.25–0.38, metallic 0.85
}