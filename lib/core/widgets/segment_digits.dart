import 'package:flutter/material.dart';

// Seven-segment digits, like a gym timer. Takes only 0-9, ':' and '/'
class SegmentDigits extends StatelessWidget {
  const SegmentDigits(
    this.text, {
    super.key,
    required this.height,
    required this.color,
    this.label,
  });

  final String text;
  final double height;
  final Color color;

  // What screen readers say, since the digits are drawn
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: CustomPaint(
        size: Size(_SegmentPainter.widthOf(text, height), height),
        painter: _SegmentPainter(text, color),
      ),
    );
  }
}

class _SegmentPainter extends CustomPainter {
  const _SegmentPainter(this.text, this.color);

  final String text;
  final Color color;

  // Lit segments per digit: a top, b-c right, d bottom, e-f left, g middle
  static const _lit = [
    'abcdef',
    'bc',
    'abged',
    'abgcd',
    'fgbc',
    'afgcd',
    'afgedc',
    'abc',
    'abcdefg',
    'abcdfg',
  ];

  static double _charWidth(String char, double height) =>
      height *
      switch (char) {
        ':' => 0.16,
        '/' => 0.4,
        _ => 0.56,
      };

  static double widthOf(String text, double height) {
    var width = height * 0.14 * (text.length - 1);
    for (final char in text.split('')) {
      width += _charWidth(char, height);
    }
    return width;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final h = size.height;
    final thick = h * 0.13;
    var x = 0.0;

    for (final char in text.split('')) {
      final w = _charWidth(char, h);

      if (char == ':') {
        for (final y in [0.32, 0.68]) {
          canvas.drawCircle(Offset(x + w / 2, h * y), h * 0.07, paint);
        }
      } else if (char == '/') {
        final from = Offset(x + thick / 2, h - thick / 2);
        final to = Offset(x + w - thick / 2, thick / 2);
        canvas.drawPath(_bar(from, to, thick), paint);
      } else {
        final left = x + thick / 2;
        final right = x + w - thick / 2;
        final top = thick / 2;
        final bottom = h - thick / 2;
        final middle = h / 2;

        for (final segment in _lit[int.parse(char)].split('')) {
          final (from, to) = switch (segment) {
            'a' => (Offset(left, top), Offset(right, top)),
            'b' => (Offset(right, top), Offset(right, middle)),
            'c' => (Offset(right, middle), Offset(right, bottom)),
            'd' => (Offset(left, bottom), Offset(right, bottom)),
            'e' => (Offset(left, middle), Offset(left, bottom)),
            'f' => (Offset(left, top), Offset(left, middle)),
            _ => (Offset(left, middle), Offset(right, middle)),
          };
          canvas.drawPath(_bar(from, to, thick), paint);
        }
      }
      x += w + h * 0.14;
    }
  }

  // A bar with pointed ends, so neighbours meet at an angle
  static Path _bar(Offset from, Offset to, double thick) {
    final along = (to - from) / (to - from).distance;
    final side = Offset(-along.dy, along.dx) * (thick / 2);
    final tip = along * (thick * 0.12);
    final shoulder = along * (thick * 0.62);

    return Path()..addPolygon([
      from + tip,
      from + shoulder + side,
      to - shoulder + side,
      to - tip,
      to - shoulder - side,
      from + shoulder - side,
    ], true);
  }

  @override
  bool shouldRepaint(_SegmentPainter old) =>
      old.text != text || old.color != color;
}
