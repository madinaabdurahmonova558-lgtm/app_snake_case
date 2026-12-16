import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../core/constants.dart';

class _Pt {
  final DateTime t;
  final double w;
  _Pt(this.t, this.w);
}

/// График веса за последние записи
class WeightChart extends StatelessWidget {
  const WeightChart({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: weightsCol.orderBy('time').limitToLast(30).snapshots(),
      builder: (context, snap) {
        final pts = <_Pt>[];
        for (final d in snap.data?.docs ?? <QueryDocumentSnapshot>[]) {
          final m = d.data() as Map<String, dynamic>;
          final w = (m['weight'] as num?)?.toDouble();
          final t = (m['time'] as Timestamp?)?.toDate();
          if (w != null && t != null) pts.add(_Pt(t, w));
        }

        return Container(
          padding: EdgeInsets.all(5.w),
          decoration: cardDeco(),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(Icons.show_chart_rounded, color: kGreen, size: 26.sp),
              SizedBox(width: 2.w),
              Expanded(
                child: Text('График веса',
                    style: TextStyle(fontSize: 19.sp, fontWeight: FontWeight.w800)),
              ),
            ]),
            SizedBox(height: 1.5.h),
            if (pts.length < 2)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 2.h),
                child: Text(
                  'Нужно минимум 2 записи веса. Нажми «Обновить» в карточке «Мой вес» на главном экране.',
                  style: TextStyle(fontSize: 14.sp, color: Colors.grey[600]),
                ),
              )
            else
              _content(pts),
          ]),
        );
      },
    );
  }

  Widget _content(List<_Pt> pts) {
    final first = pts.first;
    final last = pts.last;
    final diff = last.w - first.w;
    final diffColor = diff > 0.05
        ? Colors.orange
        : (diff < -0.05 ? Colors.teal : Colors.blueGrey);
    final diffText = '${diff > 0 ? '+' : ''}${diff.toStringAsFixed(1)} кг';

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text('${last.w.toStringAsFixed(1)} кг',
            style: TextStyle(fontSize: 26.sp, fontWeight: FontWeight.w900)),
        SizedBox(width: 3.w),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.6.h),
          decoration: BoxDecoration(
            color: diffColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(diffText,
              style: TextStyle(
                  fontSize: 14.sp, fontWeight: FontWeight.w800, color: diffColor)),
        ),
      ]),
      SizedBox(height: 2.h),
      SizedBox(
        height: 180,
        width: double.infinity,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1400),
          curve: Curves.easeOutCubic,
          builder: (_, v, _) => CustomPaint(
            size: Size.infinite,
            painter: _LinePainter(pts.map((e) => e.w).toList(), v, kGreen),
          ),
        ),
      ),
      SizedBox(height: 1.h),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(fmtDateShort(first.t),
            style: TextStyle(fontSize: 12.sp, color: Colors.grey[600])),
        Text(fmtDateShort(last.t),
            style: TextStyle(fontSize: 12.sp, color: Colors.grey[600])),
      ]),
    ]);
  }
}

class _LinePainter extends CustomPainter {
  final List<double> values;
  final double progress;
  final Color color;
  _LinePainter(this.values, this.progress, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;

    final minV = values.reduce((a, b) => a < b ? a : b);
    final maxV = values.reduce((a, b) => a > b ? a : b);
    final span = (maxV - minV) < 0.2 ? 1.0 : (maxV - minV);
    final lo = minV - span * 0.2;
    final hi = maxV + span * 0.2;
    const padX = 8.0;
    final w = size.width - padX * 2;

    Offset pt(int i) => Offset(
          padX + w * i / (values.length - 1),
          size.height - (values[i] - lo) / (hi - lo) * size.height,
        );

    // сетка
    final grid = Paint()
      ..color = Colors.grey.shade200
      ..strokeWidth = 1;
    for (int i = 0; i < 4; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    // линия
    final path = Path()..moveTo(pt(0).dx, pt(0).dy);
    for (int i = 1; i < values.length; i++) {
      path.lineTo(pt(i).dx, pt(i).dy);
    }

    final metric = path.computeMetrics().first;
    final len = metric.length * progress;
    final drawn = metric.extractPath(0, len);
    final end = metric.getTangentForOffset(len)?.position ?? pt(0);

    // заливка под линией
    final fill = Path.from(drawn)
      ..lineTo(end.dx, size.height)
      ..lineTo(pt(0).dx, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: 0.28), color.withValues(alpha: 0.0)],
        ).createShader(Offset.zero & size),
    );

    canvas.drawPath(
      drawn,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // точки
    for (int i = 0; i < values.length; i++) {
      final frac = i / (values.length - 1);
      if (frac <= progress + 0.0001) {
        canvas.drawCircle(pt(i), 6, Paint()..color = Colors.white);
        canvas.drawCircle(pt(i), 4, Paint()..color = color);
      }
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) => true;
}