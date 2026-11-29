import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

enum BeadStatus { done, current, pending }

class Bead {
  const Bead({required this.decade, required this.index, required this.status});

  /// 0–4.
  final int decade;

  /// 0 = Pai-Nosso (conta maior) e 1–10 = Ave-Marias.
  final int index;
  final BeadStatus status;
}

/// Terço completo: laço de 5 dezenas (55 contas) mais a haste com a cruz.
class RosaryPainter extends CustomPainter {
  RosaryPainter({
    required this.decadesDone,
    required this.beadsInCurrent,
    required this.decadeColors,
    required this.pendingColor,
    required this.stemColor,
  });

  static const beadsPerDecade = 11;

  final int decadesDone;
  final int beadsInCurrent;
  final List<Color> decadeColors;
  final Color pendingColor;
  final Color stemColor;

  /// As 55 contas do laço, na ordem em que são rezadas.
  late final List<Bead> beads = _buildBeads();

  List<Bead> _buildBeads() {
    final list = <Bead>[];
    for (var d = 0; d < 5; d++) {
      for (var j = 0; j < beadsPerDecade; j++) {
        final BeadStatus status;
        if (d < decadesDone) {
          status = BeadStatus.done;
        } else if (d > decadesDone) {
          status = BeadStatus.pending;
        } else {
          // Na dezena atual: Pai-Nosso conta como rezado quando já há Ave-Marias.
          final doneInDecade = beadsInCurrent == 0 ? 0 : 1 + beadsInCurrent;
          status = j < doneInDecade
              ? BeadStatus.done
              : j == doneInDecade
                  ? BeadStatus.current
                  : BeadStatus.pending;
        }
        list.add(Bead(decade: d, index: j, status: status));
      }
    }
    if (decadesDone >= 5) {
      return [for (final b in list) Bead(decade: b.decade, index: b.index, status: BeadStatus.done)];
    }
    return list;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width * 0.40, size.height * 0.30);
    final center = Offset(size.width / 2, radius + 12);

    // Haste: do fundo do laço até a cruz.
    final stemTop = center + Offset(0, radius);
    final stemEnd = stemTop + Offset(0, math.max(40, size.height - stemTop.dy - 28));
    final stem = Paint()
      ..color = stemColor
      ..strokeWidth = 2;
    canvas.drawLine(stemTop, stemEnd, stem);
    final gap = (stemEnd.dy - stemTop.dy) / 6;
    for (var i = 1; i <= 5; i++) {
      canvas.drawCircle(stemTop + Offset(0, gap * i), i == 1 || i == 5 ? 4.5 : 3.5, Paint()..color = stemColor);
    }
    final cross = stemEnd + const Offset(0, 4);
    canvas.drawLine(cross, cross + const Offset(0, 22), stem..strokeWidth = 3);
    canvas.drawLine(cross + const Offset(-8, 7), cross + const Offset(8, 7), stem);
    canvas.drawCircle(stemTop, 8, Paint()..color = stemColor); // medalha

    // Laço.
    for (var k = 0; k < beads.length; k++) {
      final b = beads[k];
      final angle = math.pi / 2 + (k + 0.5) * 2 * math.pi / beads.length;
      final pos = center + Offset(math.cos(angle), math.sin(angle)) * radius;
      final color = decadeColors[b.decade];
      final r = b.index == 0 ? 6.5 : 4.5;
      switch (b.status) {
        case BeadStatus.done:
          canvas.drawCircle(pos, r, Paint()..color = color);
        case BeadStatus.current:
          canvas.drawCircle(pos, r + 2, Paint()..color = pendingColor);
          canvas.drawCircle(
            pos, r + 2,
            Paint()
              ..color = color
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.5,
          );
        case BeadStatus.pending:
          canvas.drawCircle(pos, r, Paint()..color = pendingColor);
      }
    }
  }

  @override
  bool shouldRepaint(RosaryPainter old) =>
      old.decadesDone != decadesDone ||
      old.beadsInCurrent != beadsInCurrent ||
      old.pendingColor != pendingColor ||
      old.stemColor != stemColor ||
      old.decadeColors != decadeColors;
}
