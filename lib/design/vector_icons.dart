import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Bespoke programmatic symbols for «اللمة الحلوة».
///
/// Every symbol is drawn as Flutter vector geometry on a 24-unit grid. The
/// identity deliberately avoids emoji and generic stock-icon dependence.
enum GatheringIcon {
  logo,
  home,
  album,
  saved,
  bell,
  profile,
  occasion,
  review,
  role,
  pending,
  approved,
  rejected,
  like,
  love,
  comment,
  play,
  image,
  video,
  follow,
  shield,
  dashboard,
  users,
  request,
  send,
  logout,
  add,
  check,
  close,
  chevron,
  settings,
  clock,
  spark,
  google,
  eye,
  upload,
  menu,
  message,
  lock,
  globe,
  edit,
  camera,
  link,
  block,
  flag,
  pause,
  fullscreen,
  volume,
}

class VectorIcon extends StatelessWidget {
  const VectorIcon(
    this.icon, {
    super.key,
    this.size = 24,
    this.color,
    this.filled = false,
    this.strokeWidth = 1.8,
  });

  final GatheringIcon icon;
  final double size;
  final Color? color;
  final bool filled;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _VectorIconPainter(
          icon: icon,
          color: color ?? IconTheme.of(context).color ?? Colors.black,
          filled: filled,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class _VectorIconPainter extends CustomPainter {
  const _VectorIconPainter({
    required this.icon,
    required this.color,
    required this.filled,
    required this.strokeWidth,
  });

  final GatheringIcon icon;
  final Color color;
  final bool filled;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final softFill = Paint()
      ..color = color.withValues(alpha: filled ? 0.18 : 0.10)
      ..style = PaintingStyle.fill;

    switch (icon) {
      case GatheringIcon.logo:
        _logo(canvas, stroke, fill, softFill);
      case GatheringIcon.home:
        final arch = Path()
          ..moveTo(4.5, 20)
          ..lineTo(4.5, 11.5)
          ..quadraticBezierTo(4.5, 5.2, 12, 3.4)
          ..quadraticBezierTo(19.5, 5.2, 19.5, 11.5)
          ..lineTo(19.5, 20);
        canvas.drawPath(arch, filled ? softFill : stroke);
        if (filled) canvas.drawPath(arch, stroke);
        canvas.drawCircle(const Offset(12, 10.2), 2.1, filled ? fill : stroke);
        final body = Path()
          ..moveTo(8.2, 20)
          ..quadraticBezierTo(8.6, 15.8, 12, 15.4)
          ..quadraticBezierTo(15.4, 15.8, 15.8, 20);
        canvas.drawPath(body, stroke);
      case GatheringIcon.album:
        final back = RRect.fromRectAndRadius(
            const Rect.fromLTWH(7, 3.8, 13, 15.5), const Radius.circular(2.4));
        final front = RRect.fromRectAndRadius(
            const Rect.fromLTWH(3.8, 6.2, 13, 14), const Radius.circular(2.4));
        canvas.drawRRect(back, stroke);
        canvas.drawRRect(front, filled ? softFill : Paint()..color = Colors.transparent);
        canvas.drawRRect(front, stroke);
        canvas.drawCircle(const Offset(8.2, 10.4), 1.5, filled ? fill : stroke);
        final hills = Path()
          ..moveTo(5.2, 18.6)
          ..lineTo(9.2, 14.8)
          ..lineTo(12, 17.2)
          ..lineTo(14.2, 15.2)
          ..lineTo(16.2, 18.6);
        canvas.drawPath(hills, stroke);
      case GatheringIcon.saved:
        final ribbon = Path()
          ..moveTo(6.5, 3.8)
          ..lineTo(17.5, 3.8)
          ..lineTo(17.5, 20.4)
          ..lineTo(12, 16.2)
          ..lineTo(6.5, 20.4)
          ..close();
        canvas.drawPath(ribbon, filled ? fill : stroke);
        if (!filled) {
          canvas.drawLine(const Offset(9.4, 8), const Offset(14.6, 8), stroke);
        }
      case GatheringIcon.bell:
        final bell = Path()
          ..moveTo(6, 17.2)
          ..quadraticBezierTo(7.4, 15.8, 7.6, 12.8)
          ..lineTo(7.6, 10.2)
          ..quadraticBezierTo(7.6, 6.2, 12, 5.2)
          ..quadraticBezierTo(16.4, 6.2, 16.4, 10.2)
          ..lineTo(16.4, 12.8)
          ..quadraticBezierTo(16.6, 15.8, 18, 17.2)
          ..close();
        canvas.drawPath(bell, filled ? softFill : stroke);
        if (filled) canvas.drawPath(bell, stroke);
        canvas.drawLine(const Offset(4.8, 17.2), const Offset(19.2, 17.2), stroke);
        canvas.drawArc(const Rect.fromLTWH(9.4, 17.2, 5.2, 4.4), 0, math.pi, false, stroke);
        canvas.drawCircle(const Offset(12, 3.8), 1.15, fill);
      case GatheringIcon.profile:
        canvas.drawCircle(const Offset(12, 8), 3.6, filled ? softFill : stroke);
        if (filled) canvas.drawCircle(const Offset(12, 8), 3.6, stroke);
        final shoulders = Path()
          ..moveTo(4.8, 20.2)
          ..quadraticBezierTo(5.8, 14.8, 12, 14.4)
          ..quadraticBezierTo(18.2, 14.8, 19.2, 20.2);
        canvas.drawPath(shoulders, stroke);
      case GatheringIcon.occasion:
        _spark(canvas, const Offset(12, 10.5), 6.2, filled ? fill : stroke);
        canvas.drawLine(const Offset(5, 19.5), const Offset(19, 19.5), stroke);
        canvas.drawCircle(const Offset(5.2, 6.2), 1.15, fill);
        canvas.drawCircle(const Offset(19, 5.4), 1.35, fill);
        canvas.drawCircle(const Offset(18.4, 15.8), 1.05, fill);
      case GatheringIcon.review:
        _shield(canvas, stroke, softFill);
        final check = Path()
          ..moveTo(8.4, 12.2)
          ..lineTo(11, 14.8)
          ..lineTo(15.8, 9.4);
        canvas.drawPath(check, stroke);
      case GatheringIcon.role:
        canvas.drawCircle(const Offset(9.2, 8.2), 3.1, stroke);
        final body = Path()
          ..moveTo(3.8, 19.8)
          ..quadraticBezierTo(4.6, 14.9, 9.2, 14.5)
          ..quadraticBezierTo(12.2, 14.7, 13.8, 16.4);
        canvas.drawPath(body, stroke);
        canvas.drawCircle(const Offset(16.8, 15.8), 3.2, filled ? softFill : stroke);
        if (filled) canvas.drawCircle(const Offset(16.8, 15.8), 3.2, stroke);
        canvas.drawLine(const Offset(15.4, 15.8), const Offset(18.2, 15.8), stroke);
        canvas.drawLine(const Offset(16.8, 14.4), const Offset(16.8, 17.2), stroke);
      case GatheringIcon.pending:
        canvas.drawCircle(const Offset(12, 12), 8.2, filled ? softFill : stroke);
        if (filled) canvas.drawCircle(const Offset(12, 12), 8.2, stroke);
        canvas.drawLine(const Offset(12, 7.2), const Offset(12, 12.4), stroke);
        canvas.drawLine(const Offset(12, 12.4), const Offset(15.8, 14.6), stroke);
      case GatheringIcon.approved:
        _seal(canvas, stroke, softFill);
        final check = Path()
          ..moveTo(8.2, 12.4)
          ..lineTo(11, 15.2)
          ..lineTo(16, 9.2);
        canvas.drawPath(check, stroke);
      case GatheringIcon.rejected:
        canvas.drawCircle(const Offset(12, 12), 8.2, filled ? softFill : stroke);
        if (filled) canvas.drawCircle(const Offset(12, 12), 8.2, stroke);
        canvas.drawLine(const Offset(9, 9), const Offset(15, 15), stroke);
        canvas.drawLine(const Offset(15, 9), const Offset(9, 15), stroke);
      case GatheringIcon.like:
        final thumb = Path()
          ..moveTo(7, 20)
          ..lineTo(7, 10.8)
          ..lineTo(10.2, 10.8)
          ..lineTo(12.2, 4.8)
          ..quadraticBezierTo(15.2, 4.8, 14.6, 8.2)
          ..lineTo(14.1, 10.4)
          ..lineTo(19.2, 10.4)
          ..quadraticBezierTo(20.4, 10.4, 20.1, 12)
          ..lineTo(18.9, 18.4)
          ..quadraticBezierTo(18.7, 20, 17, 20)
          ..close();
        canvas.drawPath(thumb, filled ? fill : stroke);
        canvas.drawLine(const Offset(3.8, 10.8), const Offset(7, 10.8), stroke);
        canvas.drawLine(const Offset(3.8, 20), const Offset(7, 20), stroke);
        canvas.drawLine(const Offset(3.8, 10.8), const Offset(3.8, 20), stroke);
      case GatheringIcon.love:
        final heart = Path()
          ..moveTo(12, 20.2)
          ..cubicTo(5.4, 15.8, 3.8, 11.8, 5.2, 8.4)
          ..cubicTo(6.5, 5.2, 10.6, 5, 12, 8)
          ..cubicTo(13.4, 5, 17.5, 5.2, 18.8, 8.4)
          ..cubicTo(20.2, 11.8, 18.6, 15.8, 12, 20.2)
          ..close();
        canvas.drawPath(heart, filled ? fill : stroke);
      case GatheringIcon.comment:
        final bubble = Path()
          ..moveTo(5, 5.2)
          ..lineTo(19, 5.2)
          ..quadraticBezierTo(20.4, 5.2, 20.4, 7)
          ..lineTo(20.4, 14.8)
          ..quadraticBezierTo(20.4, 16.6, 19, 16.6)
          ..lineTo(10.4, 16.6)
          ..lineTo(5.8, 20.2)
          ..lineTo(5.8, 16.6)
          ..lineTo(5, 16.6)
          ..quadraticBezierTo(3.6, 16.6, 3.6, 14.8)
          ..lineTo(3.6, 7)
          ..quadraticBezierTo(3.6, 5.2, 5, 5.2)
          ..close();
        canvas.drawPath(bubble, filled ? softFill : stroke);
        if (filled) canvas.drawPath(bubble, stroke);
        for (final x in [8.2, 12.0, 15.8]) {
          canvas.drawCircle(Offset(x, 11), 1.15, fill);
        }
      case GatheringIcon.play:
        canvas.drawCircle(const Offset(12, 12), 8.4, filled ? softFill : stroke);
        if (filled) canvas.drawCircle(const Offset(12, 12), 8.4, stroke);
        final triangle = Path()
          ..moveTo(10, 8.2)
          ..lineTo(16.4, 12)
          ..lineTo(10, 15.8)
          ..close();
        canvas.drawPath(triangle, fill);
      case GatheringIcon.image:
        final frame = RRect.fromRectAndRadius(
            const Rect.fromLTWH(3.8, 5, 16.4, 14), const Radius.circular(2.6));
        canvas.drawRRect(frame, filled ? softFill : stroke);
        if (filled) canvas.drawRRect(frame, stroke);
        canvas.drawCircle(const Offset(8.4, 9.6), 1.6, filled ? fill : stroke);
        final hills = Path()
          ..moveTo(5, 17.8)
          ..lineTo(10, 12.8)
          ..lineTo(13.4, 15.8)
          ..lineTo(15.8, 13.8)
          ..lineTo(19, 17.8);
        canvas.drawPath(hills, stroke);
      case GatheringIcon.video:
        final frame = RRect.fromRectAndRadius(
            const Rect.fromLTWH(3.6, 6.4, 12.8, 11.2), const Radius.circular(2.6));
        canvas.drawRRect(frame, filled ? softFill : stroke);
        if (filled) canvas.drawRRect(frame, stroke);
        final lens = Path()
          ..moveTo(16.4, 10.6)
          ..lineTo(20.6, 8.2)
          ..lineTo(20.6, 15.8)
          ..lineTo(16.4, 13.4)
          ..close();
        canvas.drawPath(lens, stroke);
        final triangle = Path()
          ..moveTo(8.8, 9.6)
          ..lineTo(12.6, 12)
          ..lineTo(8.8, 14.4)
          ..close();
        canvas.drawPath(triangle, fill);
      case GatheringIcon.follow:
        canvas.drawCircle(const Offset(10, 8.2), 3.4, stroke);
        final body = Path()
          ..moveTo(4, 20)
          ..quadraticBezierTo(5, 15, 10, 14.6)
          ..quadraticBezierTo(13.4, 14.8, 15, 16.8);
        canvas.drawPath(body, stroke);
        canvas.drawLine(const Offset(17.8, 13.8), const Offset(17.8, 19.4), stroke);
        canvas.drawLine(const Offset(15, 16.6), const Offset(20.6, 16.6), stroke);
      case GatheringIcon.shield:
        _shield(canvas, stroke, softFill);
        canvas.drawCircle(const Offset(12, 10.6), 2, stroke);
        canvas.drawArc(const Rect.fromLTWH(8.8, 13.2, 6.4, 5), math.pi, math.pi, false, stroke);
      case GatheringIcon.dashboard:
        final cells = [
          const Rect.fromLTWH(4, 4, 7, 7),
          const Rect.fromLTWH(13, 4, 7, 7),
          const Rect.fromLTWH(4, 13, 7, 7),
          const Rect.fromLTWH(13, 13, 7, 7),
        ];
        for (var i = 0; i < cells.length; i++) {
          final r = RRect.fromRectAndRadius(cells[i], const Radius.circular(2));
          canvas.drawRRect(r, i == 0 && filled ? fill : stroke);
        }
      case GatheringIcon.users:
        canvas.drawCircle(const Offset(9, 8.4), 3.2, stroke);
        canvas.drawCircle(const Offset(16.8, 9.4), 2.6, stroke);
        final first = Path()
          ..moveTo(3.8, 19.8)
          ..quadraticBezierTo(4.6, 14.8, 9, 14.4)
          ..quadraticBezierTo(13.4, 14.8, 14.2, 19.8);
        final second = Path()
          ..moveTo(14.8, 15.4)
          ..quadraticBezierTo(18.8, 15.2, 20.2, 19.2);
        canvas.drawPath(first, stroke);
        canvas.drawPath(second, stroke);
      case GatheringIcon.request:
        final doc = Path()
          ..moveTo(6, 3.8)
          ..lineTo(15.2, 3.8)
          ..lineTo(18.6, 7.2)
          ..lineTo(18.6, 20.2)
          ..lineTo(6, 20.2)
          ..close();
        canvas.drawPath(doc, filled ? softFill : stroke);
        if (filled) canvas.drawPath(doc, stroke);
        canvas.drawLine(const Offset(15.2, 3.8), const Offset(15.2, 7.2), stroke);
        canvas.drawLine(const Offset(15.2, 7.2), const Offset(18.6, 7.2), stroke);
        canvas.drawCircle(const Offset(12.2, 11.2), 2, stroke);
        canvas.drawArc(const Rect.fromLTWH(8.8, 14.2, 6.8, 4.6), math.pi, math.pi, false, stroke);
      case GatheringIcon.send:
        final plane = Path()
          ..moveTo(3.8, 11.2)
          ..lineTo(20.4, 4)
          ..lineTo(15.8, 20.2)
          ..lineTo(11.6, 14.8)
          ..close();
        canvas.drawPath(plane, filled ? softFill : stroke);
        if (filled) canvas.drawPath(plane, stroke);
        canvas.drawLine(const Offset(11.6, 14.8), const Offset(20.4, 4), stroke);
      case GatheringIcon.logout:
        final door = Path()
          ..moveTo(10, 4.6)
          ..lineTo(5.2, 4.6)
          ..quadraticBezierTo(4, 4.6, 4, 6)
          ..lineTo(4, 18)
          ..quadraticBezierTo(4, 19.4, 5.2, 19.4)
          ..lineTo(10, 19.4);
        canvas.drawPath(door, stroke);
        canvas.drawLine(const Offset(10, 12), const Offset(20, 12), stroke);
        final arrow = Path()
          ..moveTo(16.4, 8.4)
          ..lineTo(20, 12)
          ..lineTo(16.4, 15.6);
        canvas.drawPath(arrow, stroke);
      case GatheringIcon.add:
        canvas.drawCircle(const Offset(12, 12), 8.4, filled ? softFill : stroke);
        if (filled) canvas.drawCircle(const Offset(12, 12), 8.4, stroke);
        canvas.drawLine(const Offset(12, 8), const Offset(12, 16), stroke);
        canvas.drawLine(const Offset(8, 12), const Offset(16, 12), stroke);
      case GatheringIcon.check:
        final check = Path()
          ..moveTo(4.8, 12.6)
          ..lineTo(9.6, 17.2)
          ..lineTo(19.2, 6.8);
        canvas.drawPath(check, stroke);
      case GatheringIcon.close:
        canvas.drawLine(const Offset(6, 6), const Offset(18, 18), stroke);
        canvas.drawLine(const Offset(18, 6), const Offset(6, 18), stroke);
      case GatheringIcon.chevron:
        final chevron = Path()
          ..moveTo(14.8, 5.4)
          ..lineTo(8.4, 12)
          ..lineTo(14.8, 18.6);
        canvas.drawPath(chevron, stroke);
      case GatheringIcon.settings:
        canvas.drawCircle(const Offset(12, 12), 3.2, stroke);
        for (var i = 0; i < 8; i++) {
          final angle = i * math.pi / 4;
          final inner = Offset(12 + math.cos(angle) * 5.6, 12 + math.sin(angle) * 5.6);
          final outer = Offset(12 + math.cos(angle) * 8.2, 12 + math.sin(angle) * 8.2);
          canvas.drawLine(inner, outer, stroke);
        }
      case GatheringIcon.clock:
        canvas.drawCircle(const Offset(12, 12), 8.4, stroke);
        canvas.drawLine(const Offset(12, 7.4), const Offset(12, 12.2), stroke);
        canvas.drawLine(const Offset(12, 12.2), const Offset(15.8, 14.4), stroke);
      case GatheringIcon.spark:
        _spark(canvas, const Offset(12, 12), 7.4, filled ? fill : stroke);
      case GatheringIcon.google:
        // A clean G monogram drawn programmatically, without copying a
        // raster logo asset.
        canvas.drawArc(const Rect.fromLTWH(4.4, 4.4, 15.2, 15.2), -0.55,
            math.pi * 1.72, false, stroke);
        canvas.drawLine(const Offset(12.2, 12), const Offset(19.8, 12), stroke);
        canvas.drawLine(const Offset(19.8, 12), const Offset(19.8, 16.4), stroke);
      case GatheringIcon.eye:
        final eye = Path()
          ..moveTo(2.8, 12)
          ..quadraticBezierTo(7, 5.8, 12, 5.8)
          ..quadraticBezierTo(17, 5.8, 21.2, 12)
          ..quadraticBezierTo(17, 18.2, 12, 18.2)
          ..quadraticBezierTo(7, 18.2, 2.8, 12)
          ..close();
        canvas.drawPath(eye, filled ? softFill : stroke);
        if (filled) canvas.drawPath(eye, stroke);
        canvas.drawCircle(const Offset(12, 12), 3, filled ? fill : stroke);
      case GatheringIcon.upload:
        canvas.drawLine(const Offset(12, 16.4), const Offset(12, 5), stroke);
        final arrow = Path()
          ..moveTo(7.4, 9.4)
          ..lineTo(12, 4.8)
          ..lineTo(16.6, 9.4);
        canvas.drawPath(arrow, stroke);
        final tray = Path()
          ..moveTo(4.6, 15.4)
          ..lineTo(4.6, 19)
          ..quadraticBezierTo(4.6, 20.4, 6, 20.4)
          ..lineTo(18, 20.4)
          ..quadraticBezierTo(19.4, 20.4, 19.4, 19)
          ..lineTo(19.4, 15.4);
        canvas.drawPath(tray, stroke);
      case GatheringIcon.message:
        final bubble = RRect.fromRectAndRadius(
            const Rect.fromLTWH(3.6, 5, 16.8, 11.6), const Radius.circular(3));
        canvas.drawRRect(bubble, filled ? softFill : stroke);
        if (filled) canvas.drawRRect(bubble, stroke);
        final tail = Path()
          ..moveTo(8, 16.6)
          ..lineTo(5.6, 20.4)
          ..lineTo(5.6, 16.6);
        canvas.drawPath(tail, stroke);
        for (final x in [8.2, 12.0, 15.8]) {
          canvas.drawCircle(Offset(x, 10.8), 1.05, fill);
        }
      case GatheringIcon.lock:
        canvas.drawArc(const Rect.fromLTWH(7.6, 4.2, 8.8, 9), math.pi, math.pi, false, stroke);
        final body = RRect.fromRectAndRadius(
            const Rect.fromLTWH(5.4, 10.4, 13.2, 9.6), const Radius.circular(2.6));
        canvas.drawRRect(body, filled ? softFill : stroke);
        if (filled) canvas.drawRRect(body, stroke);
        canvas.drawCircle(const Offset(12, 14.6), 1.5, fill);
        canvas.drawLine(const Offset(12, 15.8), const Offset(12, 17.6), stroke);
      case GatheringIcon.globe:
        canvas.drawCircle(const Offset(12, 12), 8.4, filled ? softFill : stroke);
        if (filled) canvas.drawCircle(const Offset(12, 12), 8.4, stroke);
        canvas.drawLine(const Offset(3.6, 12), const Offset(20.4, 12), stroke);
        canvas.drawArc(const Rect.fromLTWH(7.8, 3.6, 8.4, 16.8), -math.pi / 2, math.pi, false, stroke);
        canvas.drawArc(const Rect.fromLTWH(7.8, 3.6, 8.4, 16.8), math.pi / 2, math.pi, false, stroke);
      case GatheringIcon.edit:
        final pencil = Path()
          ..moveTo(15.8, 4.6)
          ..lineTo(19.4, 8.2)
          ..lineTo(9.4, 18.2)
          ..lineTo(4.8, 19.4)
          ..lineTo(6, 14.8)
          ..close();
        canvas.drawPath(pencil, filled ? softFill : stroke);
        if (filled) canvas.drawPath(pencil, stroke);
        canvas.drawLine(const Offset(13.8, 6.6), const Offset(17.4, 10.2), stroke);
      case GatheringIcon.camera:
        final body = RRect.fromRectAndRadius(
            const Rect.fromLTWH(3.6, 7.4, 16.8, 12), const Radius.circular(2.8));
        canvas.drawRRect(body, filled ? softFill : stroke);
        if (filled) canvas.drawRRect(body, stroke);
        final top = Path()
          ..moveTo(8.4, 7.4)
          ..lineTo(10, 4.8)
          ..lineTo(14, 4.8)
          ..lineTo(15.6, 7.4);
        canvas.drawPath(top, stroke);
        canvas.drawCircle(const Offset(12, 13.4), 3.2, filled ? fill : stroke);
      case GatheringIcon.link:
        canvas.drawArc(const Rect.fromLTWH(3.8, 8.6, 9, 6.8), math.pi * 0.75, math.pi * 1.1, false, stroke);
        canvas.drawArc(const Rect.fromLTWH(11.2, 8.6, 9, 6.8), -math.pi * 0.25, math.pi * 1.1, false, stroke);
        canvas.drawLine(const Offset(9.4, 12), const Offset(14.6, 12), stroke);
      case GatheringIcon.block:
        canvas.drawCircle(const Offset(12, 12), 8.4, stroke);
        canvas.drawLine(const Offset(6.2, 17.8), const Offset(17.8, 6.2), stroke);
      case GatheringIcon.flag:
        canvas.drawLine(const Offset(6, 20.4), const Offset(6, 3.8), stroke);
        final flag = Path()
          ..moveTo(6, 4.6)
          ..quadraticBezierTo(11, 3.2, 18.4, 5.4)
          ..quadraticBezierTo(13.4, 8.4, 6, 10.6)
          ..close();
        canvas.drawPath(flag, filled ? fill : stroke);
      case GatheringIcon.pause:
        canvas.drawCircle(const Offset(12, 12), 8.4, filled ? softFill : stroke);
        if (filled) canvas.drawCircle(const Offset(12, 12), 8.4, stroke);
        canvas.drawLine(const Offset(9.6, 8.6), const Offset(9.6, 15.4), stroke);
        canvas.drawLine(const Offset(14.4, 8.6), const Offset(14.4, 15.4), stroke);
      case GatheringIcon.fullscreen:
        for (final corner in [
          [const Offset(4, 9), const Offset(4, 4), const Offset(9, 4)],
          [const Offset(15, 4), const Offset(20, 4), const Offset(20, 9)],
          [const Offset(20, 15), const Offset(20, 20), const Offset(15, 20)],
          [const Offset(9, 20), const Offset(4, 20), const Offset(4, 15)],
        ]) {
          final path = Path()..moveTo(corner[0].dx, corner[0].dy);
          for (final point in corner.skip(1)) {
            path.lineTo(point.dx, point.dy);
          }
          canvas.drawPath(path, stroke);
        }
      case GatheringIcon.volume:
        final speaker = Path()
          ..moveTo(4.4, 9.6)
          ..lineTo(8.2, 9.6)
          ..lineTo(13.4, 5.4)
          ..lineTo(13.4, 18.6)
          ..lineTo(8.2, 14.4)
          ..lineTo(4.4, 14.4)
          ..close();
        canvas.drawPath(speaker, filled ? fill : stroke);
        canvas.drawArc(const Rect.fromLTWH(13.8, 8.4, 6, 7.2), -math.pi / 3, math.pi * 2 / 3, false, stroke);
        canvas.drawArc(const Rect.fromLTWH(15.4, 6.2, 7, 11.6), -math.pi / 3, math.pi * 2 / 3, false, stroke);
      case GatheringIcon.menu:
        for (final y in [7.0, 12.0, 17.0]) {
          canvas.drawLine(Offset(5, y), Offset(19, y), stroke);
        }
    }
    canvas.restore();
  }

  void _logo(Canvas canvas, Paint stroke, Paint fill, Paint softFill) {
    final arch = Path()
      ..moveTo(4.2, 20.4)
      ..lineTo(4.2, 12)
      ..quadraticBezierTo(4.2, 4.8, 12, 3.2)
      ..quadraticBezierTo(19.8, 4.8, 19.8, 12)
      ..lineTo(19.8, 20.4);
    canvas.drawPath(arch, softFill);
    canvas.drawPath(arch, stroke);
    // Three gathered figures: one central, two beside it.
    canvas.drawCircle(const Offset(12, 9.2), 2.15, fill);
    canvas.drawCircle(const Offset(7.8, 11), 1.65, fill);
    canvas.drawCircle(const Offset(16.2, 11), 1.65, fill);
    final bodies = Path()
      ..moveTo(8.4, 20.2)
      ..quadraticBezierTo(9, 15.2, 12, 14.8)
      ..quadraticBezierTo(15, 15.2, 15.6, 20.2)
      ..moveTo(5.6, 20.2)
      ..quadraticBezierTo(6.2, 16.4, 8.6, 15.8)
      ..moveTo(18.4, 20.2)
      ..quadraticBezierTo(17.8, 16.4, 15.4, 15.8);
    canvas.drawPath(bodies, stroke);
    _spark(canvas, const Offset(18.4, 5.2), 2.2, fill);
  }

  void _shield(Canvas canvas, Paint stroke, Paint softFill) {
    final shield = Path()
      ..moveTo(12, 3.4)
      ..lineTo(18.8, 5.8)
      ..lineTo(18.8, 11.4)
      ..quadraticBezierTo(18.8, 17.2, 12, 20.6)
      ..quadraticBezierTo(5.2, 17.2, 5.2, 11.4)
      ..lineTo(5.2, 5.8)
      ..close();
    canvas.drawPath(shield, softFill);
    canvas.drawPath(shield, stroke);
  }

  void _seal(Canvas canvas, Paint stroke, Paint softFill) {
    final path = Path();
    for (var i = 0; i < 24; i++) {
      final radius = i.isEven ? 8.6 : 7.7;
      final angle = -math.pi / 2 + i * math.pi / 12;
      final point = Offset(12 + math.cos(angle) * radius, 12 + math.sin(angle) * radius);
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, softFill);
    canvas.drawPath(path, stroke);
  }

  void _spark(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(center.dx + radius * 0.18, center.dy - radius * 0.18,
          center.dx + radius, center.dy)
      ..quadraticBezierTo(center.dx + radius * 0.18, center.dy + radius * 0.18,
          center.dx, center.dy + radius)
      ..quadraticBezierTo(center.dx - radius * 0.18, center.dy + radius * 0.18,
          center.dx - radius, center.dy)
      ..quadraticBezierTo(center.dx - radius * 0.18, center.dy - radius * 0.18,
          center.dx, center.dy - radius)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_VectorIconPainter oldDelegate) =>
      icon != oldDelegate.icon ||
      color != oldDelegate.color ||
      filled != oldDelegate.filled ||
      strokeWidth != oldDelegate.strokeWidth;
}
