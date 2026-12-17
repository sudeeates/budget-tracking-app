import 'dart:math' as math;
import 'package:flutter/material.dart';

Color kategoriRengiGetir(String kategori) {
  switch (kategori) {
    case 'Kira & Fatura':
      return const Color(0xFF112D46);
    case 'Mutfak & Gıda':
      return const Color(0xFF1696B4);
    case 'Ulaşım':
      return const Color(0xFF2B6CB0);
    case 'Eğitim':
      return const Color(0xFF4A5568);
    case 'Eğlence':
      return const Color(0xFF805AD5);
    default:
      return const Color(0xFF718096);
  }
}

class KategoriDagilimKarti extends StatelessWidget {
  final Map<String, double> kategoriGiderleri;
  final double toplamGider;

  const KategoriDagilimKarti({
    super.key,
    required this.kategoriGiderleri,
    required this.toplamGider,
  });

  @override
  Widget build(BuildContext context) {
    final entries = kategoriGiderleri.entries.toList();

    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE2E5EC)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Kategori Gider Dağılımı',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF112D46),
                  ),
                ),
                Text(
                  '${entries.length} kategori',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF5A6577),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (entries.isEmpty || toplamGider <= 0)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    'Henüz gider kaydı bulunmuyor.',
                    style: TextStyle(color: Color(0xFF5A6577)),
                  ),
                ),
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final darEkran = constraints.maxWidth < 460;
                  final donutWidget = SizedBox(
                    width: 148,
                    height: 148,
                    child: CustomPaint(
                      painter: _DonutGrafikPainter(
                        kategoriGiderleri: kategoriGiderleri,
                        toplamGider: toplamGider,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Gider',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF5A6577),
                              ),
                            ),
                            Text(
                              '${toplamGider.toStringAsFixed(0)} ₺',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF112D46),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );

                  final listeWidget = Column(
                    children: entries.map((entry) {
                      final yuzde = toplamGider > 0
                          ? (entry.value / toplamGider) * 100
                          : 0.0;
                      final renk = kategoriRengiGetir(entry.key);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: renk,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    entry.key,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF1E293B),
                                    ),
                                  ),
                                ),
                                Text(
                                  '%${yuzde.toStringAsFixed(0)}  •  ${entry.value.toStringAsFixed(0)} ₺',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF112D46),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: (entry.value / toplamGider).clamp(0.0, 1.0),
                                minHeight: 5,
                                backgroundColor: const Color(0xFFE8E8ED),
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(renk),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  );

                  if (darEkran) {
                    return Column(
                      children: [
                        donutWidget,
                        const SizedBox(height: 18),
                        listeWidget,
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      donutWidget,
                      const SizedBox(width: 20),
                      Expanded(child: listeWidget),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _DonutGrafikPainter extends CustomPainter {
  final Map<String, double> kategoriGiderleri;
  final double toplamGider;

  _DonutGrafikPainter({
    required this.kategoriGiderleri,
    required this.toplamGider,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 22.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = const Color(0xFFE8E8ED)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    if (toplamGider <= 0 || kategoriGiderleri.isEmpty) return;

    double startAngle = -math.pi / 2;
    const gap = 0.04;

    for (final entry in kategoriGiderleri.entries) {
      final rawSweep = (entry.value / toplamGider) * (2 * math.pi);
      final sweepAngle = math.max(0.0, rawSweep - gap);

      final paint = Paint()
        ..color = kategoriRengiGetir(entry.key)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );

      startAngle += rawSweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutGrafikPainter oldDelegate) {
    return oldDelegate.toplamGider != toplamGider ||
        oldDelegate.kategoriGiderleri.length != kategoriGiderleri.length;
  }
}

class GelirGiderKarsilastirmaKarti extends StatelessWidget {
  final double toplamGelir;
  final double toplamGider;

  const GelirGiderKarsilastirmaKarti({
    super.key,
    required this.toplamGelir,
    required this.toplamGider,
  });

  @override
  Widget build(BuildContext context) {
    final maxDeger = math.max(toplamGelir, toplamGider);
    final gelirOrani = maxDeger > 0 ? (toplamGelir / maxDeger).clamp(0.0, 1.0) : 0.0;
    final giderOrani = maxDeger > 0 ? (toplamGider / maxDeger).clamp(0.0, 1.0) : 0.0;
    final net = toplamGelir - toplamGider;
    final tasarrufYuzdesi =
        toplamGelir > 0 ? ((net / toplamGelir) * 100).clamp(-100.0, 100.0) : 0.0;

    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE2E5EC)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Gelir — Gider Dengesi',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF112D46),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: net >= 0
                        ? const Color(0xFFE6F6F8)
                        : const Color(0xFFFDECEC),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Net Oran: %${tasarrufYuzdesi.toStringAsFixed(0)}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: net >= 0
                          ? const Color(0xFF1696B4)
                          : Colors.redAccent,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _KarsilastirmaSatiri(
              baslik: 'Gelir',
              tutarMetni: '+${toplamGelir.toStringAsFixed(0)} ₺',
              oran: gelirOrani,
              renk: const Color(0xFF1696B4),
            ),
            const SizedBox(height: 12),
            _KarsilastirmaSatiri(
              baslik: 'Gider',
              tutarMetni: '-${toplamGider.toStringAsFixed(0)} ₺',
              oran: giderOrani,
              renk: const Color(0xFF112D46),
            ),
          ],
        ),
      ),
    );
  }
}

class _KarsilastirmaSatiri extends StatelessWidget {
  final String baslik;
  final String tutarMetni;
  final double oran;
  final Color renk;

  const _KarsilastirmaSatiri({
    required this.baslik,
    required this.tutarMetni,
    required this.oran,
    required this.renk,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              baslik,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
              ),
            ),
            Text(
              tutarMetni,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: renk,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: oran,
            minHeight: 10,
            backgroundColor: const Color(0xFFE8E8ED),
            valueColor: AlwaysStoppedAnimation<Color>(renk),
          ),
        ),
      ],
    );
  }
}
