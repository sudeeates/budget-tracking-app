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

// ---------- Backend (WebSharp API) JSON dönüşümleri ----------
extension FinansKaydiJson on FinansKaydi {
  static FinansKaydi fromJson(Map<String, dynamic> j) => FinansKaydi(
        id: j['id'] as String,
        baslik: j['baslik'] as String,
        tutar: (j['tutar'] as num).toDouble(),
        kategori: j['kategori'] as String,
        tip: IslemTipi.values.byName(j['tip'] as String),
        tarih: DateTime.parse(j['tarih'] as String).toLocal(),
        not: (j['not'] as String?) ?? '',
      );

  Map<String, dynamic> toJson() => {
        'baslik': baslik,
        'tutar': tutar,
        'kategori': kategori,
        'tip': tip.name,
        'not': not,
        'tarih': tarih.toUtc().toIso8601String(),
      };
}
