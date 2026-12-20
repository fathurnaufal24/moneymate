import 'package:flutter/material.dart';

/// The two peaks double as a letter M and an upward trend.
class MoneyMateLogo extends StatelessWidget {
  const MoneyMateLogo({super.key, this.inverse = false});

  final bool inverse;

  @override
  Widget build(BuildContext context) {
    final color = inverse
        ? Colors.white
        : Theme.of(context).colorScheme.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(size: const Size(39, 34), painter: _Peaks(color)),
        const SizedBox(width: 9),
        Text(
          'MoneyMate',
          style: TextStyle(
            color: inverse
                ? Colors.white
                : Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w800,
            fontSize: 23,
            letterSpacing: -1,
          ),
        ),
      ],
    );
  }
}

class _Peaks extends CustomPainter {
  const _Peaks(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..strokeWidth = 6.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(4, 27)
        ..lineTo(12, 9)
        ..lineTo(19, 24)
        ..lineTo(28, 5),
      stroke,
    );
    canvas.drawLine(
      const Offset(31, 17),
      const Offset(35, 27),
      stroke
        ..color = color == Colors.white
            ? const Color(0xffffcc77)
            : const Color(0xffff9745),
    );
  }

  @override
  bool shouldRepaint(_Peaks oldDelegate) => color != oldDelegate.color;
}

/// A shared illustration for the welcome page and the balance card.
class LakeScene extends StatelessWidget {
  const LakeScene({super.key, required this.child, this.balance = false});

  final Widget child;
  final bool balance;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(painter: _Landscape(balance)),
          ),
        ),
        if (balance)
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xff193897),
                    Color(0xd52343b2),
                    Color(0x002343b2),
                  ],
                  stops: [0, .39, .82],
                ),
              ),
            ),
          ),
        child,
      ],
    );
  }
}

class _Landscape extends CustomPainter {
  const _Landscape(this.balance);
  final bool balance;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.clipRect(bounds);
    final space = balance ? size.height : size.height - 54;
    final height = (size.width * .72).clamp(1.0, space < 1 ? 1.0 : space);
    final top = size.height - height;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xff1c43bc),
            Color(0xff4176ed),
            Color(0xff91bdff),
            Color(0xffffd3ab),
            Color(0xffffb27e),
          ],
          stops: [0, .42, .59, .71, 1],
        ).createShader(bounds),
    );

    // Fit the lake against the lower edge, leaving clear sky for the wordmark.
    canvas.translate(0, top);
    canvas.scale(size.width / 500, height / 320);
    final fill = Paint();
    void shape(Path path, int color) =>
        canvas.drawPath(path, fill..color = Color(color));
    void line(double x, double y, double length, double width, int color) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, length, width),
          Radius.circular(width),
        ),
        fill..color = Color(color),
      );
    }

    void cloud(double x, double y, double scale) {
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(scale);
      shape(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(4, -7, 25, -7)
          ..cubicTo(32, -23, 48, -17, 54, -14)
          ..cubicTo(66, -46, 105, -41, 116, -16)
          ..quadraticBezierTo(136, -19, 145, -5)
          ..lineTo(176, 0)
          ..close(),
        0x66ffffff,
      );
      line(27, 5, 81, 2, 0x66ffffff);
      line(113, 5, 12, 2, 0x66ffffff);
      canvas.restore();
    }

    cloud(-45, 121, 1.05);
    cloud(402, 100, .87);
    cloud(180, 153, .48);
    cloud(41, 151, .45);

    // Keep circles and the balloon round on both phones and wide cards.
    canvas.save();
    canvas.translate(352, 166);
    canvas.scale(1, (size.width / 500 * 320 / height).clamp(0.8, 1.8));
    for (final (r, c) in [
      (69.0, 0x18fff4bf),
      (54.0, 0x34fff4bf),
      (39.0, 0xfffff2c8),
    ]) {
      canvas.drawCircle(Offset.zero, r, fill..color = Color(c));
    }
    canvas.restore();
    line(362, 160, 75, 3, 0xaaffedde);
    line(389, 154, 40, 2, 0xaaffedde);
    shape(
      Path()
        ..moveTo(0, 138)
        ..lineTo(99, 188)
        ..lineTo(179, 155)
        ..lineTo(216, 171)
        ..lineTo(236, 167)
        ..lineTo(313, 196)
        ..lineTo(404, 157)
        ..lineTo(442, 169)
        ..lineTo(500, 139)
        ..lineTo(500, 240)
        ..lineTo(0, 240),
      0xff98a6ed,
    );
    shape(
      Path()
        ..moveTo(0, 152)
        ..quadraticBezierTo(38, 147, 76, 169)
        ..lineTo(129, 183)
        ..lineTo(147, 180)
        ..lineTo(267, 219)
        ..lineTo(348, 198)
        ..lineTo(377, 196)
        ..lineTo(446, 172)
        ..lineTo(500, 163)
        ..lineTo(500, 244)
        ..lineTo(0, 244),
      0xff647fda,
    );
    shape(
      Path()
        ..moveTo(0, 173)
        ..cubicTo(68, 169, 121, 214, 180, 214)
        ..lineTo(261, 231)
        ..lineTo(500, 186)
        ..lineTo(500, 244)
        ..lineTo(0, 244),
      0xff4561bd,
    );
    const water = Rect.fromLTWH(0, 228, 500, 92);
    canvas.drawRect(
      water,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xff91c6ff), Color(0xff3767dc)],
        ).createShader(water),
    );
    for (final (i, w) in [92.0, 57.0, 74.0, 43.0, 18.0, 33.0, 12.0].indexed) {
      line(345 - w / 2 + (i.isEven ? 5 : -5), 230 + i * 5, w, 2.6, 0xbaffefc5);
    }
    line(205, 242, 60, 2, 0x88ffffff);
    line(280, 262, 34, 2, 0x66ffffff);
    line(187, 270, 85, 2, 0x77ffffff);
    line(304, 288, 78, 2, 0x66ffffff);
    void pine(double x, double y, double h, int color) {
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(h / 100);
      shape(
        Path()
          ..moveTo(0, -100)
          ..lineTo(13, -59)
          ..lineTo(7, -62)
          ..lineTo(19, -32)
          ..lineTo(11, -36)
          ..lineTo(25, -6)
          ..lineTo(3, -10)
          ..lineTo(3, 0)
          ..lineTo(-3, 0)
          ..lineTo(-3, -10)
          ..lineTo(-25, -6)
          ..lineTo(-11, -36)
          ..lineTo(-19, -32)
          ..lineTo(-7, -62)
          ..lineTo(-13, -59)
          ..close(),
        color,
      );
      canvas.restore();
    }

    for (var i = 0; i < 50; i++) {
      pine(i * 4.0, 203 + i * .81, 12 + (i * 17 % 25).toDouble(), 0xff2b4ba3);
      pine(
        500 - i * 3.0,
        200 + i * .68,
        9 + (i * 13 % 25).toDouble(),
        0xff3452ad,
      );
    }
    shape(
      Path()
        ..moveTo(0, 191)
        ..lineTo(231, 244)
        ..lineTo(0, 244),
      0xff2b4ba3,
    );
    shape(
      Path()
        ..moveTo(500, 185)
        ..lineTo(331, 235)
        ..lineTo(500, 235),
      0xff3452ad,
    );
    shape(
      Path()
        ..moveTo(0, 222)
        ..cubicTo(138, 230, 148, 296, 374, 319)
        ..lineTo(500, 320)
        ..lineTo(0, 320),
      0xff172f80,
    );
    shape(
      Path()
        ..moveTo(500, 229)
        ..quadraticBezierTo(450, 263, 409, 265)
        ..lineTo(247, 320)
        ..lineTo(500, 320),
      0xff1e3a90,
    );
    for (final (x, y, h) in [
      (6, 261, 135),
      (40, 264, 90),
      (75, 277, 123),
      (101, 279, 70),
      (128, 287, 55),
      (159, 296, 36),
      (424, 303, 65),
      (455, 278, 87),
      (488, 291, 149),
    ]) {
      pine(x.toDouble(), y.toDouble(), h.toDouble(), 0xff15296f);
    }
    shape(
      Path()
        ..moveTo(0, 276)
        ..quadraticBezierTo(197, 325, 335, 304)
        ..lineTo(500, 261)
        ..lineTo(500, 320)
        ..lineTo(0, 320),
      0xff112566,
    );

    // A small flock flying towards the sun.
    for (final (x, y, s) in [(233, 103, 1.0), (267, 91, .7), (246, 80, .55)]) {
      canvas.save();
      canvas.translate(
        x.toDouble() + (balance ? 70 : 0),
        y.toDouble() - (balance ? 35 : 0),
      );
      canvas.scale(s);
      shape(
        Path()
          ..moveTo(-13, -4)
          ..quadraticBezierTo(-5, -5, 0, 0)
          ..quadraticBezierTo(6, -9, 13, -7)
          ..quadraticBezierTo(5, -4, 1, 5)
          ..quadraticBezierTo(-5, -2, -13, -4),
        0xff253e91,
      );
      canvas.restore();
    }
    canvas.save();
    canvas.translate(balance ? 422 : 143, balance ? 69 : 115);
    final scale =
        (balance ? .75 : 1.0) * (height / size.width * 1.7).clamp(.55, 1.0);
    canvas.scale(
      scale,
      scale * (size.width / 500 * 320 / height).clamp(.8, 1.45),
    );
    final rope = Paint()
      ..strokeWidth = 1.5
      ..color = const Color(0xff684568);
    canvas.drawLine(const Offset(-11, 39), const Offset(-6, 54), rope);
    canvas.drawLine(const Offset(11, 39), const Offset(6, 54), rope);
    line(-8, 51, 16, 11, 0xff804055);
    line(-9, 51, 18, 4, 0xffffba59);
    void balloon(double width, int color) {
      shape(
        Path()
          ..moveTo(0, -43)
          ..cubicTo(-width * .64, -43, -width, -26, -width, -6)
          ..cubicTo(-width, 16, -width * .49, 28, -width * .26, 41)
          ..lineTo(width * .26, 41)
          ..cubicTo(width * .49, 28, width, 16, width, -6)
          ..cubicTo(width, -26, width * .64, -43, 0, -43),
        color,
      );
    }

    balloon(39, 0xffff693a);
    balloon(27, 0xffffedc1);
    balloon(12, 0xffff8541);
    line(-11, 39, 22, 4, 0xffdb4b36);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Landscape oldDelegate) => balance != oldDelegate.balance;
}
