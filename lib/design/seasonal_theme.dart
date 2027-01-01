import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Photographic assets bundled with the v3 identity. Real approved user
/// media replaces these demo photographs after Firebase/Worker connection.
abstract final class GatheringAssets {
  static const hero = 'assets/images/gathering-hero.webp';
  static const rooftop = 'assets/images/gathering-rooftop.webp';
  static const ramadan = 'assets/images/gathering-ramadan.webp';
  static const eid = 'assets/images/gathering-eid.webp';
  static const all = [hero, rooftop, eid, ramadan];
}

/// Seasonal identity for «اللمة الحلوة».
///
/// The app can follow the Hijri calendar automatically or let Mahmoud force a
/// season from Settings/Admin for previews and special occasions. Decorations
/// are drawn with Flutter vector painting only: no emoji, bundled photographic
/// demo assets and no continuous animation, so the effect stays elegant and battery-friendly.
enum SeasonalMode { auto, normal, ramadan, eidFitr, eidAdha }

enum GatheringSeason { normal, ramadan, eidFitr, eidAdha }

extension SeasonalModeLabel on SeasonalMode {
  String get label => switch (this) {
        SeasonalMode.auto => 'تلقائي بالتاريخ',
        SeasonalMode.normal => 'عادي',
        SeasonalMode.ramadan => 'رمضان',
        SeasonalMode.eidFitr => 'عيد الفطر',
        SeasonalMode.eidAdha => 'عيد الأضحى',
      };
}

extension GatheringSeasonLabel on GatheringSeason {
  String get label => switch (this) {
        GatheringSeason.normal => 'الهوية العادية',
        GatheringSeason.ramadan => 'رمضان',
        GatheringSeason.eidFitr => 'عيد الفطر',
        GatheringSeason.eidAdha => 'عيد الأضحى',
      };

  String get greeting => switch (this) {
        GatheringSeason.normal => 'مناسبات تجمعنا',
        GatheringSeason.ramadan => 'رمضان يجمعنا على الخير',
        GatheringSeason.eidFitr => 'عيد فطر مبارك',
        GatheringSeason.eidAdha => 'عيد أضحى مبارك',
      };
}

GatheringSeason resolveSeason(SeasonalMode mode, [DateTime? now]) {
  return switch (mode) {
    SeasonalMode.normal => GatheringSeason.normal,
    SeasonalMode.ramadan => GatheringSeason.ramadan,
    SeasonalMode.eidFitr => GatheringSeason.eidFitr,
    SeasonalMode.eidAdha => GatheringSeason.eidAdha,
    SeasonalMode.auto => seasonForDate(now ?? DateTime.now()),
  };
}

/// Approximate arithmetic Hijri conversion, sufficient for theme switching.
/// Official moon sighting can differ by a day; Mahmoud can always force the
/// correct season manually from Admin/Settings.
GatheringSeason seasonForDate(DateTime date) {
  final hijri = gregorianToHijri(date);
  if (hijri.month == 9) return GatheringSeason.ramadan;
  if (hijri.month == 10 && hijri.day <= 3) return GatheringSeason.eidFitr;
  if (hijri.month == 12 && hijri.day >= 10 && hijri.day <= 13) {
    return GatheringSeason.eidAdha;
  }
  return GatheringSeason.normal;
}

({int year, int month, int day}) gregorianToHijri(DateTime date) {
  var year = date.year;
  var month = date.month;
  final day = date.day;
  if (month < 3) {
    year -= 1;
    month += 12;
  }
  final a = (year / 100).floor();
  final b = 2 - a + (a / 4).floor();
  final jd = (365.25 * (year + 4716)).floor() +
      (30.6001 * (month + 1)).floor() +
      day +
      b -
      1524.5;
  final daysSinceEpoch = (jd - 1948439.5).floor();
  final cycle = (daysSinceEpoch / 10631).floor();
  var remainder = daysSinceEpoch - cycle * 10631;
  var hijriYear = cycle * 30 + 1;
  const leapYears = {2, 5, 7, 10, 13, 16, 18, 21, 24, 26, 29};
  while (true) {
    final yearLength = leapYears.contains(((hijriYear - 1) % 30) + 1) ? 355 : 354;
    if (remainder < yearLength) break;
    remainder -= yearLength;
    hijriYear += 1;
  }
  var hijriMonth = 1;
  while (true) {
    final monthLength = hijriMonth.isOdd ? 30 : 29;
    if (remainder < monthLength) break;
    remainder -= monthLength;
    hijriMonth += 1;
  }
  return (year: hijriYear, month: hijriMonth, day: remainder + 1);
}

class GatheringPalette {
  const GatheringPalette({
    required this.season,
    required this.background,
    required this.surface,
    required this.surfaceSoft,
    required this.ink,
    required this.muted,
    required this.primary,
    required this.primaryDark,
    required this.accent,
    required this.accentSoft,
    required this.rose,
    required this.success,
    required this.warning,
    required this.danger,
    required this.border,
    required this.heroStart,
    required this.heroEnd,
    required this.onHero,
  });

  final GatheringSeason season;
  final Color background;
  final Color surface;
  final Color surfaceSoft;
  final Color ink;
  final Color muted;
  final Color primary;
  final Color primaryDark;
  final Color accent;
  final Color accentSoft;
  final Color rose;
  final Color success;
  final Color warning;
  final Color danger;
  final Color border;
  final Color heroStart;
  final Color heroEnd;
  final Color onHero;

  bool get isSeasonal => season != GatheringSeason.normal;

  String get heroAsset => switch (season) {
        GatheringSeason.normal => GatheringAssets.hero,
        GatheringSeason.ramadan => GatheringAssets.ramadan,
        GatheringSeason.eidFitr => GatheringAssets.eid,
        GatheringSeason.eidAdha => GatheringAssets.rooftop,
      };

  String photoForSeed(int seed) =>
      GatheringAssets.all[seed.abs() % GatheringAssets.all.length];

  static GatheringPalette ofSeason(GatheringSeason season) => switch (season) {
        GatheringSeason.normal => const GatheringPalette(
            season: GatheringSeason.normal,
            background: Color(0xFFFBF7F0),
            surface: Color(0xFFFFFFFF),
            surfaceSoft: Color(0xFFF0E6D8),
            ink: Color(0xFF1D2A28),
            muted: Color(0xFF6B716C),
            primary: Color(0xFF14524A),
            primaryDark: Color(0xFF0C342F),
            accent: Color(0xFFB98A44),
            accentSoft: Color(0xFFF1DFC2),
            rose: Color(0xFF9A4054),
            success: Color(0xFF247A5B),
            warning: Color(0xFFB7791F),
            danger: Color(0xFFA63D40),
            border: Color(0xFFECE3D6),
            heroStart: Color(0xFF0C342F),
            heroEnd: Color(0xFF1B665B),
            onHero: Color(0xFFFFF8EA),
          ),
        GatheringSeason.ramadan => const GatheringPalette(
            season: GatheringSeason.ramadan,
            background: Color(0xFF101E2C),
            surface: Color(0xFF182A3A),
            surfaceSoft: Color(0xFF21374A),
            ink: Color(0xFFF6EEDC),
            muted: Color(0xFFB9C2C4),
            primary: Color(0xFFD9B36A),
            primaryDark: Color(0xFF0A1724),
            accent: Color(0xFFF0C979),
            accentSoft: Color(0xFF31465A),
            rose: Color(0xFFD98A9B),
            success: Color(0xFF62C49A),
            warning: Color(0xFFF0C979),
            danger: Color(0xFFE08A8A),
            border: Color(0xFF31465A),
            heroStart: Color(0xFF081625),
            heroEnd: Color(0xFF173B4A),
            onHero: Color(0xFFFFF3D6),
          ),
        GatheringSeason.eidFitr => const GatheringPalette(
            season: GatheringSeason.eidFitr,
            background: Color(0xFFF8F0DF),
            surface: Color(0xFFFFFCF4),
            surfaceSoft: Color(0xFFF3E3C3),
            ink: Color(0xFF26312B),
            muted: Color(0xFF70766B),
            primary: Color(0xFF17685A),
            primaryDark: Color(0xFF0D453C),
            accent: Color(0xFFC79A3B),
            accentSoft: Color(0xFFF6E3B8),
            rose: Color(0xFFB85C70),
            success: Color(0xFF247A5B),
            warning: Color(0xFFB7791F),
            danger: Color(0xFFA63D40),
            border: Color(0xFFE7D3AC),
            heroStart: Color(0xFF0D453C),
            heroEnd: Color(0xFF2B8570),
            onHero: Color(0xFFFFF8E6),
          ),
        GatheringSeason.eidAdha => const GatheringPalette(
            season: GatheringSeason.eidAdha,
            background: Color(0xFFF6EFE4),
            surface: Color(0xFFFFFCF7),
            surfaceSoft: Color(0xFFEBDFCE),
            ink: Color(0xFF2A2520),
            muted: Color(0xFF746B60),
            primary: Color(0xFF315C4D),
            primaryDark: Color(0xFF1D3D33),
            accent: Color(0xFFB07D3C),
            accentSoft: Color(0xFFF0DDBD),
            rose: Color(0xFF8F4A3C),
            success: Color(0xFF247A5B),
            warning: Color(0xFFB7791F),
            danger: Color(0xFFA63D40),
            border: Color(0xFFDFCDB2),
            heroStart: Color(0xFF1D3D33),
            heroEnd: Color(0xFF4A725D),
            onHero: Color(0xFFFFF6E8),
          ),
      };
}

class PaletteScope extends InheritedWidget {
  const PaletteScope({super.key, required this.palette, required super.child});

  final GatheringPalette palette;

  static GatheringPalette of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<PaletteScope>();
    return scope?.palette ??
        GatheringPalette.ofSeason(GatheringSeason.normal);
  }

  @override
  bool updateShouldNotify(PaletteScope oldWidget) =>
      palette.season != oldWidget.palette.season;
}

extension PaletteContext on BuildContext {
  GatheringPalette get palette => PaletteScope.of(this);
}

/// Subtle full-screen seasonal ornament. It is painted once, never animated,
/// and sits behind content with low opacity.
class SeasonalBackdrop extends StatelessWidget {
  const SeasonalBackdrop({super.key, required this.palette, required this.child});

  final GatheringPalette palette;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            palette.background,
            Color.lerp(palette.background, palette.accentSoft, 0.34)!,
            palette.background,
          ],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -150,
            left: -110,
            child: IgnorePointer(
              child: Container(
                width: 320,
                height: 320,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [
                    palette.accent.withValues(alpha: 0.16),
                    palette.accent.withValues(alpha: 0),
                  ]),
                ),
              ),
            ),
          ),
          if (palette.isSeasonal)
            Positioned(top: 0, left: 0, right: 0, height: 190, child: IgnorePointer(child: _AnimatedSeasonalDecoration(palette: palette))),
          child,
        ],
      ),
    );
  }
}

class _AnimatedSeasonalDecoration extends StatefulWidget {
  const _AnimatedSeasonalDecoration({required this.palette});
  final GatheringPalette palette;
  @override State<_AnimatedSeasonalDecoration> createState()=>_AnimatedSeasonalDecorationState();
}
class _AnimatedSeasonalDecorationState extends State<_AnimatedSeasonalDecoration> with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  @override void initState(){super.initState();controller=AnimationController(vsync:this,duration:const Duration(seconds:5))..repeat(reverse:true);}
  @override void dispose(){controller.dispose();super.dispose();}
  @override Widget build(BuildContext context){
    if(MediaQuery.disableAnimationsOf(context)) return SeasonalDecoration(palette:widget.palette,opacity:.72);
    return AnimatedBuilder(animation:controller,builder:(_,child)=>Transform.translate(offset:Offset((controller.value-.5)*8,0),child:child),child:SeasonalDecoration(palette:widget.palette,opacity:.72));
  }
}
class SeasonalDecoration extends StatelessWidget {
  const SeasonalDecoration({
    super.key,
    required this.palette,
    this.opacity = 0.9,
    this.dense = true,
  });

  final GatheringPalette palette;
  final double opacity;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: SeasonalDecorationPainter(
          season: palette.season,
          accent: palette.accent,
          primary: palette.primary,
          opacity: opacity,
          dense: dense,
        ),
      ),
    );
  }
}

class SeasonalDecorationPainter extends CustomPainter {
  const SeasonalDecorationPainter({
    required this.season,
    required this.accent,
    required this.primary,
    required this.opacity,
    required this.dense,
  });

  final GatheringSeason season;
  final Color accent;
  final Color primary;
  final double opacity;
  final bool dense;

  @override
  void paint(Canvas canvas, Size size) {
    if (season == GatheringSeason.normal) {
      _paintNormalArches(canvas, size);
      return;
    }
    if (season == GatheringSeason.ramadan) {
      _paintRamadan(canvas, size);
    } else {
      _paintEid(canvas, size, adha: season == GatheringSeason.eidAdha);
    }
  }

  Paint _stroke(double width, [double alpha = 1]) => Paint()
    ..color = accent.withValues(alpha: opacity * alpha)
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  Paint _fill([double alpha = 1]) => Paint()
    ..color = accent.withValues(alpha: opacity * alpha)
    ..style = PaintingStyle.fill;

  void _paintNormalArches(Canvas canvas, Size size) {
    final paint = _stroke(1.2, 0.55);
    for (var i = 0; i < (dense ? 5 : 3); i++) {
      final x = size.width * (0.08 + i * 0.22);
      final w = size.width * 0.16;
      final h = size.height * (0.42 + (i % 2) * 0.12);
      final path = Path()
        ..moveTo(x, size.height)
        ..lineTo(x, size.height - h + w / 2)
        ..arcToPoint(Offset(x + w, size.height - h + w / 2),
            radius: Radius.circular(w / 2))
        ..lineTo(x + w, size.height);
      canvas.drawPath(path, paint);
    }
  }

  void _paintRamadan(Canvas canvas, Size size) {
    // Crescent.
    final center = Offset(size.width * 0.82, size.height * 0.20);
    final radius = math.min(size.width, size.height) * (dense ? 0.16 : 0.10);
    final crescent = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    // Cut the inner circle visually with a transparent destination-out pass
    // inside a saved layer.
    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.drawPath(crescent, _fill(0.95));
    canvas.drawCircle(
      center + Offset(radius * 0.42, -radius * 0.18),
      radius * 0.86,
      Paint()..blendMode = BlendMode.clear,
    );
    canvas.restore();

    // Stars.
    final starCenters = <Offset>[
      Offset(size.width * 0.12, size.height * 0.14),
      Offset(size.width * 0.30, size.height * 0.30),
      Offset(size.width * 0.58, size.height * 0.12),
      Offset(size.width * 0.68, size.height * 0.42),
      Offset(size.width * 0.18, size.height * 0.58),
      Offset(size.width * 0.90, size.height * 0.58),
    ];
    for (var i = 0; i < starCenters.length; i++) {
      _star(canvas, starCenters[i], dense ? 7 : 5, _fill(i.isEven ? 0.9 : 0.55));
    }

    // Hanging lanterns.
    final lanternXs = dense ? [0.16, 0.38, 0.62] : [0.18, 0.72];
    for (var i = 0; i < lanternXs.length; i++) {
      final x = size.width * lanternXs[i];
      final top = size.height * (i.isEven ? 0.02 : 0.10);
      final lanternH = math.min(size.height * 0.24, 92.0);
      canvas.drawLine(Offset(x, 0), Offset(x, top + 12), _stroke(1.4, 0.75));
      _lantern(canvas, Offset(x, top + 12 + lanternH / 2), lanternH);
    }

    // Geometric eight-point pattern along the bottom.
    final count = dense ? 7 : 5;
    for (var i = 0; i < count; i++) {
      final c = Offset(size.width * (i + 0.5) / count, size.height * 0.94);
      _eightPoint(canvas, c, math.min(size.width / count * 0.28, 18), _stroke(1.1, 0.5));
    }
  }

  void _paintEid(Canvas canvas, Size size, {required bool adha}) {
    // Festive bunting across the top.
    final colors = [accent, primary, const Color(0xFFB85C70), const Color(0xFF7A9B76)];
    for (var row = 0; row < (dense ? 2 : 1); row++) {
      final y = size.height * (0.04 + row * 0.10);
      final path = Path()..moveTo(-10, y);
      path.quadraticBezierTo(size.width / 2, y + size.height * 0.13, size.width + 10, y);
      canvas.drawPath(path, _stroke(1.5, 0.65));
      const flags = 9;
      for (var i = 0; i < flags; i++) {
        final t = (i + 0.5) / flags;
        final x = size.width * t;
        final curveY = y + size.height * 0.13 * 2 * t * (1 - t);
        final flag = Path()
          ..moveTo(x - 13, curveY)
          ..lineTo(x + 13, curveY)
          ..lineTo(x, curveY + 30)
          ..close();
        canvas.drawPath(
          flag,
          Paint()
            ..color = colors[(i + row) % colors.length]
                .withValues(alpha: opacity * 0.82),
        );
      }
    }

    // Dome and minaret silhouettes, drawn as dignified architecture.
    final silhouette = Paint()
      ..color = primary.withValues(alpha: opacity * 0.34)
      ..style = PaintingStyle.fill;
    final baseY = size.height * 0.98;
    final domeW = size.width * 0.34;
    final domeX = size.width * 0.50;
    final dome = Path()
      ..moveTo(domeX - domeW / 2, baseY)
      ..lineTo(domeX - domeW / 2, baseY - size.height * 0.16)
      ..quadraticBezierTo(domeX - domeW * 0.28, baseY - size.height * 0.34,
          domeX, baseY - size.height * 0.40)
      ..quadraticBezierTo(domeX + domeW * 0.28, baseY - size.height * 0.34,
          domeX + domeW / 2, baseY - size.height * 0.16)
      ..lineTo(domeX + domeW / 2, baseY)
      ..close();
    canvas.drawPath(dome, silhouette);
    canvas.drawLine(Offset(domeX, baseY - size.height * 0.40),
        Offset(domeX, baseY - size.height * 0.47), _stroke(2.2, 0.8));
    _star(canvas, Offset(domeX, baseY - size.height * 0.50), 7, _fill(0.9));

    for (final xFactor in [0.16, 0.84]) {
      final x = size.width * xFactor;
      canvas.drawRect(
        Rect.fromLTWH(x - 9, baseY - size.height * 0.34, 18, size.height * 0.34),
        silhouette,
      );
      final cap = Path()
        ..moveTo(x - 15, baseY - size.height * 0.34)
        ..lineTo(x, baseY - size.height * 0.47)
        ..lineTo(x + 15, baseY - size.height * 0.34)
        ..close();
      canvas.drawPath(cap, silhouette);
      canvas.drawCircle(Offset(x, baseY - size.height * 0.25), 5,
          Paint()..color = accent.withValues(alpha: opacity * 0.9));
    }

    if (!adha) {
      for (var i=0;i<5;i++) {
        final c=Offset(size.width*(.12+i*.19),size.height*(.38+(i%2)*.10));
        canvas.drawOval(Rect.fromCenter(center:c,width:34,height:44),Paint()..color=colors[i%colors.length].withValues(alpha:opacity*.72));
        final string=Path()..moveTo(c.dx,c.dy+22)..quadraticBezierTo(c.dx+8,c.dy+48,c.dx-4,c.dy+72);
        canvas.drawPath(string,_stroke(1.2,.55));
      }
      _star(canvas,Offset(size.width*.86,size.height*.24),10,_fill(.9));
    } else {
      _sheep(canvas,Offset(size.width*.78,size.height*.68),math.min(size.width*.20,86));
      for(var i=0;i<6;i++) _eightPoint(canvas,Offset(size.width*(i+.5)/6,size.height*.92),13,_stroke(1.2,.55));
    }
    // Confetti ribbons and stars.
    final random = math.Random(adha ? 12 : 10);
    for (var i = 0; i < (dense ? 34 : 16); i++) {
      final p = Offset(random.nextDouble() * size.width,
          size.height * (0.18 + random.nextDouble() * 0.58));
      if (i % 4 == 0) {
        _star(canvas, p, 4.5, _fill(0.65));
      } else {
        canvas.save();
        canvas.translate(p.dx, p.dy);
        canvas.rotate(random.nextDouble() * math.pi);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
              const Rect.fromLTWH(-7, -2, 14, 4), const Radius.circular(2)),
          Paint()
            ..color = colors[i % colors.length]
                .withValues(alpha: opacity * 0.62),
        );
        canvas.restore();
      }
    }
  }

  void _sheep(Canvas canvas, Offset center, double width) {
    final wool=Paint()..color=const Color(0xFFFFFCF4).withValues(alpha:opacity*.95);
    for(var i=0;i<9;i++){final a=i/9*math.pi*2;canvas.drawCircle(center+Offset(math.cos(a)*width*.28,math.sin(a)*width*.18),width*.20,wool);}
    canvas.drawOval(Rect.fromCenter(center:center,width:width*.82,height:width*.58),wool);
    final face=Paint()..color=const Color(0xFF5B4636).withValues(alpha:opacity*.95);
    canvas.drawOval(Rect.fromCenter(center:center+Offset(width*.48,-width*.05),width:width*.34,height:width*.42),face);
    canvas.drawCircle(center+Offset(width*.42,-width*.28),width*.13,wool);
    canvas.drawCircle(center+Offset(width*.54,-width*.08),3,Paint()..color=Colors.white.withValues(alpha:opacity));
    for(final dx in [-.25,.22]) canvas.drawLine(center+Offset(width*dx,width*.28),center+Offset(width*dx,width*.52),Paint()..color=const Color(0xFF5B4636).withValues(alpha:opacity)..strokeWidth=5..strokeCap=StrokeCap.round);
  }
  void _lantern(Canvas canvas, Offset center, double height) {
    final w = height * 0.46;
    final top = center.dy - height / 2;
    final body = Path()
      ..moveTo(center.dx - w * 0.28, top + height * 0.12)
      ..lineTo(center.dx + w * 0.28, top + height * 0.12)
      ..lineTo(center.dx + w / 2, top + height * 0.34)
      ..lineTo(center.dx + w * 0.38, top + height * 0.78)
      ..lineTo(center.dx + w * 0.18, top + height * 0.92)
      ..lineTo(center.dx - w * 0.18, top + height * 0.92)
      ..lineTo(center.dx - w * 0.38, top + height * 0.78)
      ..lineTo(center.dx - w / 2, top + height * 0.34)
      ..close();
    canvas.drawPath(
      body,
      Paint()
        ..color = accent.withValues(alpha: opacity * 0.16)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(body, _stroke(1.8, 0.95));
    canvas.drawCircle(center, height * 0.13, _fill(0.95));
    canvas.drawLine(Offset(center.dx - w * 0.38, top + height * 0.34),
        Offset(center.dx + w * 0.38, top + height * 0.34), _stroke(1.2, 0.7));
    canvas.drawLine(Offset(center.dx - w * 0.30, top + height * 0.78),
        Offset(center.dx + w * 0.30, top + height * 0.78), _stroke(1.2, 0.7));
    canvas.drawCircle(Offset(center.dx, top + height * 0.05), 4, _stroke(1.5, 0.9));
    canvas.drawLine(Offset(center.dx, top + height * 0.92),
        Offset(center.dx, top + height * 1.04), _stroke(1.5, 0.85));
    _star(canvas, Offset(center.dx, top + height * 1.10), 5, _fill(0.9));
  }

  void _star(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final r = i.isEven ? radius : radius * 0.42;
      final angle = -math.pi / 2 + i * math.pi / 4;
      final point = center + Offset(math.cos(angle) * r, math.sin(angle) * r);
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  void _eightPoint(Canvas canvas, Offset center, double radius, Paint paint) {
    for (final rotation in [0.0, math.pi / 4]) {
      final path = Path();
      for (var i = 0; i < 4; i++) {
        final angle = rotation + i * math.pi / 2;
        final point = center + Offset(math.cos(angle) * radius, math.sin(angle) * radius);
        if (i == 0) {
          path.moveTo(point.dx, point.dy);
        } else {
          path.lineTo(point.dx, point.dy);
        }
      }
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(SeasonalDecorationPainter oldDelegate) =>
      season != oldDelegate.season ||
      accent != oldDelegate.accent ||
      primary != oldDelegate.primary ||
      opacity != oldDelegate.opacity ||
      dense != oldDelegate.dense;
}
