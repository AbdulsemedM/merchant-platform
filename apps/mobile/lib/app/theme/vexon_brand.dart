import 'package:flutter/material.dart';

/// The Vexon palette (brand kit, 2026-12-10).
abstract final class VexonColors {
  static const primary = Color(0xFF087E78);
  static const deep = Color(0xFF0F4F4C);
  static const accent = Color(0xFF20B2A5);
  static const light = Color(0xFFD9F2EE);
  static const background = Color(0xFFF3F8F7);
  static const text = Color(0xFF172C2B);
  static const border = Color(0xFFE5EAEA);
  static const success = Color(0xFF16845B);
  static const warning = Color(0xFFD99019);
  static const error = Color(0xFFD94A4A);

  /// The mark's lower blade: the accent a quarter of the way to deep teal.
  static const accentShade = Color(0xFF1C998F);
}

/// The X mark in a 100 × 100 box: a chevron (the left halves of both
/// strokes) and the right halves as two blades, cut apart by a gap.
///
/// The Android launcher icon and splash (`res/drawable/ic_launcher_*.xml`)
/// draw the same polygons; `brand_test.dart` checks they agree.
abstract final class VexonMarkGeometry {
  static const chevron = [
    Offset(8, 16),
    Offset(32, 16),
    Offset(62, 50),
    Offset(32, 84),
    Offset(8, 84),
    Offset(38, 50),
  ];
  static const upperBlade = [Offset(68, 16), Offset(92, 16), Offset(66, 45.467), Offset(54, 31.867)];
  static const lowerBlade = [Offset(54, 68.133), Offset(66, 54.533), Offset(92, 84), Offset(68, 84)];

  /// The part of the box the mark covers.
  static const bounds = Rect.fromLTRB(8, 16, 92, 84);
}

/// The X mark. On teal ([onDark]) the chevron is white; on light surfaces
/// it is deep teal.
class VexonMark extends StatelessWidget {
  const VexonMark({super.key, this.size = 48, this.onDark = false});

  /// The mark's width; its height follows.
  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    const bounds = VexonMarkGeometry.bounds;
    return CustomPaint(
      size: Size(size, size * bounds.height / bounds.width),
      painter: _MarkPainter(chevron: onDark ? Colors.white : VexonColors.deep),
    );
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter({required this.chevron});

  final Color chevron;

  @override
  void paint(Canvas canvas, Size size) {
    const bounds = VexonMarkGeometry.bounds;
    final scale = size.width / bounds.width;
    canvas
      ..save()
      ..scale(scale)
      ..translate(-bounds.left, -bounds.top);
    void fill(List<Offset> points, Color color) =>
        canvas.drawPath(Path()..addPolygon(points, true), Paint()..color = color..isAntiAlias = true);
    fill(VexonMarkGeometry.chevron, chevron);
    fill(VexonMarkGeometry.upperBlade, VexonColors.accent);
    fill(VexonMarkGeometry.lowerBlade, VexonColors.accentShade);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.chevron != chevron;
}

/// VEXON, with the mark as its X. Not translated: it is the name.
class VexonWordmark extends StatelessWidget {
  const VexonWordmark({super.key, this.height = 32, this.onDark = false});

  /// The height of the capitals.
  final double height;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final color = onDark ? Colors.white : VexonColors.deep;
    // Plus Jakarta Sans capitals are about 0.72 of the font size.
    final style = TextStyle(
      fontFamily: 'PlusJakartaSans',
      fontWeight: FontWeight.w800,
      fontSize: height / 0.72,
      height: 1,
      letterSpacing: height * 0.06,
      color: color,
    );
    return Semantics(
      label: 'VEXON',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text('VE', style: style),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: height * 0.04),
            child: VexonMark(size: height * VexonMarkGeometry.bounds.width / VexonMarkGeometry.bounds.height, onDark: onDark),
          ),
          Text('ON', style: style),
        ],
      ),
    );
  }
}

/// The mark, the name and [tagline], centred: the top of the first screens.
class VexonBrandHeader extends StatelessWidget {
  const VexonBrandHeader({super.key, required this.tagline});

  final String tagline;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      key: const ValueKey('brand-header'),
      children: [
        const VexonMark(size: 72),
        const SizedBox(height: 16),
        const VexonWordmark(height: 28),
        const SizedBox(height: 8),
        Text(tagline, textAlign: TextAlign.center, style: theme.textTheme.bodyLarge?.copyWith(color: VexonColors.text)),
      ],
    );
  }
}
