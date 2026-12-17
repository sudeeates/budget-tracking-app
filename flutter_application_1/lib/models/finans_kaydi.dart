enum IslemTipi { gider, gelir }

enum ButceAlarmSeviyesi { guvenli, uyari, kritik }

class FinansKaydi {
  final String id;
  final String baslik;
  final double tutar;
  final String kategori;
  final IslemTipi tip;
  final DateTime tarih;
  final String not;

  const FinansKaydi({
    required this.id,
    required this.baslik,
    required this.tutar,
    required this.kategori,
    required this.tip,
    required this.tarih,
    this.not = '',
  });

  FinansKaydi copyWith({
    String? id,
    String? baslik,
    double? tutar,
    String? kategori,
    IslemTipi? tip,
    DateTime? tarih,
    String? not,
  }) {
    return FinansKaydi(
      id: id ?? this.id,
      baslik: baslik ?? this.baslik,
      tutar: tutar ?? this.tutar,
      kategori: kategori ?? this.kategori,
      tip: tip ?? this.tip,
      tarih: tarih ?? this.tarih,
      not: not ?? this.not,
    );
  }
}