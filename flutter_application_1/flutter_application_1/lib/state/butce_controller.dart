import 'package:flutter/material.dart';
import '../models/finans_kaydi.dart';

class KullaniciHesabi {
  final String adSoyad;
  final String eposta;
  final String sifre;
  final double aylikButceLimiti;

  const KullaniciHesabi({
    required this.adSoyad,
    required this.eposta,
    required this.sifre,
    required this.aylikButceLimiti,
  });
}

class EkstraButceKalemi {
  final String id;
  final String aciklama;
  final double tutar;
  final DateTime tarih;

  const EkstraButceKalemi({
    required this.id,
    required this.aciklama,
    required this.tutar,
    required this.tarih,
  });
}

class BirikimHareketi {
  final String id;
  final String baslik;
  final double tutar;
  final DateTime tarih;

  const BirikimHareketi({
    required this.id,
    required this.baslik,
    required this.tutar,
    required this.tarih,
  });
}

class KategoriGorselTema {
  final Color arkaPlan;
  final Color cerceve;
  final Color vurgu;
  final IconData ikon;

  const KategoriGorselTema({
    required this.arkaPlan,
    required this.cerceve,
    required this.vurgu,
    required this.ikon,
  });
}

class ButceController extends ChangeNotifier {
  String _kullaniciAdi = 'Sude Ateş';
  String _aktifEposta = 'sude.ates@example.com';
  double _aylikButceLimiti = 15000;
  double _birikimHedefi = 10000;
  IslemTipi? _seciliTipFiltresi;
  String _seciliKategori = 'Tümü';
  String _aramaMetni = '';

  final List<String> _ozelKategoriler = [];
  final List<EkstraButceKalemi> _ekstraButceler = [];
  final List<BirikimHareketi> _birikimHareketleri = [
    BirikimHareketi(
      id: 'b1',
      baslik: 'Aylık Kumbara Ayırma',
      tutar: 1500,
      tarih: DateTime(2026, 12, 3),
    ),
  ];

  static const Map<String, double> planlananDagilimYuzdeleri = {
    'Kira & Fatura': 35,
    'Mutfak & Gıda': 25,
    'Ulaşım': 15,
    'Eğlence': 15,
    'Tasarruf': 10,
  };

  static const Map<String, KategoriGorselTema> _kategoriTemalari = {
    'Tümü': KategoriGorselTema(
      arkaPlan: Color(0xFFF3F6FF),
      cerceve: Color(0xFF93B4FF),
      vurgu: Color(0xFF4F6DF5),
      ikon: Icons.grid_view_rounded,
    ),
    'Kira & Fatura': KategoriGorselTema(
      arkaPlan: Color(0xFFEDFBF3),
      cerceve: Color(0xFF68D391),
      vurgu: Color(0xFF2F855A),
      ikon: Icons.home_work_rounded,
    ),
    'Mutfak & Gıda': KategoriGorselTema(
      arkaPlan: Color(0xFFFFF8EB),
      cerceve: Color(0xFFF6AD55),
      vurgu: Color(0xFFD97706),
      ikon: Icons.shopping_basket_rounded,
    ),
    'Ulaşım': KategoriGorselTema(
      arkaPlan: Color(0xFFFDF0F8),
      cerceve: Color(0xFFF472B6),
      vurgu: Color(0xFFDB2777),
      ikon: Icons.directions_subway_rounded,
    ),
    'Eğitim': KategoriGorselTema(
      arkaPlan: Color(0xFFF3F1FF),
      cerceve: Color(0xFFA78BFA),
      vurgu: Color(0xFF7C3AED),
      ikon: Icons.school_rounded,
    ),
    'Eğlence': KategoriGorselTema(
      arkaPlan: Color(0xFFFFF1F1),
      cerceve: Color(0xFFF87171),
      vurgu: Color(0xFFDC2626),
      ikon: Icons.local_movies_rounded,
    ),
    'Gelir / Burs': KategoriGorselTema(
      arkaPlan: Color(0xFFECFEFF),
      cerceve: Color(0xFF2DD4BF),
      vurgu: Color(0xFF0D9488),
      ikon: Icons.account_balance_wallet_rounded,
    ),
    'Tasarruf': KategoriGorselTema(
      arkaPlan: Color(0xFFFFFBEB),
      cerceve: Color(0xFFFBBF24),
      vurgu: Color(0xFFB45309),
      ikon: Icons.savings_rounded,
    ),
    'Sağlık': KategoriGorselTema(
      arkaPlan: Color(0xFFEFF8FF),
      cerceve: Color(0xFF38BDF8),
      vurgu: Color(0xFF0284C7),
      ikon: Icons.health_and_safety_rounded,
    ),
    'Giyim': KategoriGorselTema(
      arkaPlan: Color(0xFFFAF5FF),
      cerceve: Color(0xFFC084FC),
      vurgu: Color(0xFF9333EA),
      ikon: Icons.checkroom_rounded,
    ),
  };

  static KategoriGorselTema kategoriTemasiGetir(String kategori) {
    if (_kategoriTemalari.containsKey(kategori)) {
      return _kategoriTemalari[kategori]!;
    }
    final renkHavuzu = [
      const KategoriGorselTema(
        arkaPlan: Color(0xFFEFFAF5),
        cerceve: Color(0xFF34D399),
        vurgu: Color(0xFF059669),
        ikon: Icons.category_rounded,
      ),
      const KategoriGorselTema(
        arkaPlan: Color(0xFFFFF7ED),
        cerceve: Color(0xFFFB923C),
        vurgu: Color(0xFFEA580C),
        ikon: Icons.local_offer_rounded,
      ),
      const KategoriGorselTema(
        arkaPlan: Color(0xFFEEF2FF),
        cerceve: Color(0xFF818CF8),
        vurgu: Color(0xFF4F46E5),
        ikon: Icons.stars_rounded,
      ),
    ];
    return renkHavuzu[kategori.hashCode.abs() % renkHavuzu.length];
  }

  static IconData kategoriSemboluGetir(String kategori) {
    return kategoriTemasiGetir(kategori).ikon;
  }

  final List<KullaniciHesabi> _kayitliHesaplar = [
    const KullaniciHesabi(
      adSoyad: 'Sude Ateş',
      eposta: 'sude.ates@example.com',
      sifre: '123456',
      aylikButceLimiti: 15000,
    ),
  ];

  final List<FinansKaydi> _kayitlar = [
    FinansKaydi(
      id: '1',
      baslik: 'Kredi / Burs Ödemesi',
      tutar: 8500,
      kategori: 'Gelir / Burs',
      tip: IslemTipi.gelir,
      tarih: DateTime(2026, 12, 1),
      not: 'Aylık düzenli gelir',
    ),
    FinansKaydi(
      id: '2',
      baslik: 'Aylık Kira Katkısı',
      tutar: 5200,
      kategori: 'Kira & Fatura',
      tip: IslemTipi.gider,
      tarih: DateTime(2026, 12, 2),
      not: 'Oda ve ortak gider payı',
    ),
    FinansKaydi(
      id: '3',
      baslik: 'Market & Mutfak Alışverişi',
      tutar: 2150,
      kategori: 'Mutfak & Gıda',
      tip: IslemTipi.gider,
      tarih: DateTime(2026, 12, 4),
      not: 'Haftalık gıda ve kahve stoğu',
    ),
    FinansKaydi(
      id: '4',
      baslik: 'Toplu Taşıma / İstanbulkart',
      tutar: 1180,
      kategori: 'Ulaşım',
      tip: IslemTipi.gider,
      tarih: DateTime(2026, 12, 6),
      not: 'Tramvay ve metro yüklemesi',
    ),
    FinansKaydi(
      id: '5',
      baslik: 'Kitap & Teknik Kaynak',
      tutar: 790,
      kategori: 'Eğitim',
      tip: IslemTipi.gider,
      tarih: DateTime(2026, 12, 8),
      not: 'Sınav ve proje kaynakları',
    ),
  ];

  String get kullaniciAdi => _kullaniciAdi;
  String get aktifEposta => _aktifEposta;
  double get temelButceLimiti => _aylikButceLimiti;
  double get toplamEkstraButce =>
      _ekstraButceler.fold(0.0, (toplam, e) => toplam + e.tutar);
  double get aylikButceLimiti => _aylikButceLimiti + toplamEkstraButce;
  List<EkstraButceKalemi> get ekstraButceler =>
      List.unmodifiable(_ekstraButceler);

  double get birikimHedefi => _birikimHedefi;
  double get toplamBirikim =>
      _birikimHareketleri.fold(0.0, (toplam, b) => toplam + b.tutar);
  double get birikimOrani {
    if (_birikimHedefi <= 0) return 0;
    return toplamBirikim / _birikimHedefi;
  }

  List<BirikimHareketi> get birikimHareketleri =>
      List.unmodifiable(_birikimHareketleri.reversed);

  void birikimHedefiGuncelle(double yeniHedef) {
    if (yeniHedef > 0) {
      _birikimHedefi = yeniHedef;
      notifyListeners();
    }
  }

  void kumbarayaEkle({
    required double tutar,
    String baslik = 'Kumbara Katkısı',
  }) {
    if (tutar <= 0) return;
    _birikimHareketleri.add(
      BirikimHareketi(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        baslik: baslik.trim().isEmpty ? 'Kumbara Katkısı' : baslik.trim(),
        tutar: tutar,
        tarih: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void birikimHareketiSil(String id) {
    _birikimHareketleri.removeWhere((b) => b.id == id);
    notifyListeners();
  }

  IslemTipi? get seciliTipFiltresi => _seciliTipFiltresi;
  String get seciliKategori => _seciliKategori;
  String get aramaMetni => _aramaMetni;
  List<FinansKaydi> get tumKayitlar => List.unmodifiable(_kayitlar);

  List<String> get kategoriler {
    const varsayilan = [
      'Tümü',
      'Kira & Fatura',
      'Mutfak & Gıda',
      'Ulaşım',
      'Eğitim',
      'Eğlence',
      'Gelir / Burs',
    ];
    final set = <String>{...varsayilan, ..._ozelKategoriler};
    for (final k in _kayitlar) {
      set.add(k.kategori);
    }
    return set.toList();
  }

  void ozelKategoriEkle(String yeniKategori) {
    final temiz = yeniKategori.trim();
    if (temiz.isEmpty) return;
    final varMi =
        kategoriler.any((k) => k.toLowerCase() == temiz.toLowerCase());
    if (!varMi) {
      _ozelKategoriler.add(temiz);
      notifyListeners();
    }
  }

  void ekstraButceEkle({
    required double tutar,
    String aciklama = 'Beklenmedik harcama desteği',
  }) {
    if (tutar <= 0) return;
    _ekstraButceler.add(
      EkstraButceKalemi(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        aciklama: aciklama.trim().isEmpty
            ? 'Beklenmedik harcama desteği'
            : aciklama.trim(),
        tutar: tutar,
        tarih: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void ekstraButceleriSifirla() {
    _ekstraButceler.clear();
    notifyListeners();
  }

  double get toplamGelir {
    return _kayitlar
        .where((k) => k.tip == IslemTipi.gelir)
        .fold(0.0, (toplam, k) => toplam + k.tutar);
  }

  double get toplamGider {
    return _kayitlar
        .where((k) => k.tip == IslemTipi.gider)
        .fold(0.0, (toplam, k) => toplam + k.tutar);
  }

  double get netBakiye => toplamGelir - toplamGider;

  double get butceKullanimOrani {
    final aktifLimit = aylikButceLimiti;
    if (aktifLimit <= 0) return 0;
    return toplamGider / aktifLimit;
  }

  ButceAlarmSeviyesi get alarmSeviyesi {
    final yuzde = butceKullanimOrani * 100;
    if (yuzde >= 100) return ButceAlarmSeviyesi.kritik;
    if (yuzde >= 80) return ButceAlarmSeviyesi.uyari;
    return ButceAlarmSeviyesi.guvenli;
  }

  String get alarmMesaji {
    final yuzde = (butceKullanimOrani * 100).toStringAsFixed(0);
    final limit = aylikButceLimiti;
    final gider = toplamGider;

    if (butceKullanimOrani >= 1.0) {
      final asim = (gider - limit).toStringAsFixed(0);
      return 'KIRMIZI ALARM (%$yuzde): Limit $asim ₺ aşıldı! Ekstra bütçe ekle veya harcama azalt.';
    }
    if (butceKullanimOrani >= 0.8) {
      final kalan = (limit - gider).toStringAsFixed(0);
      return 'SARI ALARM (%$yuzde): Limite yaklaştın, kalan harcama payın $kalan ₺.';
    }
    final kalan = (limit - gider).toStringAsFixed(0);
    return 'GÜVENLİ (%$yuzde): Kalan bütçe payın $kalan ₺.';
  }

  List<String> get kategoriUyarilari {
    final uyarilar = <String>[];
    final giderler = kategoriGiderleri;
    final aktifLimit = aylikButceLimiti;
    if (aktifLimit <= 0) return uyarilar;

    planlananDagilimYuzdeleri.forEach((kategori, hedefYuzde) {
      if (kategori == 'Tasarruf') return;
      final hedefTutar = aktifLimit * (hedefYuzde / 100);
      final harcanan = giderler[kategori] ?? 0;
      if (hedefTutar > 0) {
        final oran = (harcanan / hedefTutar) * 100;
        if (oran >= 100) {
          uyarilar.add(
            '$kategori hedefi %${oran.toStringAsFixed(0)} ile aşıldı.',
          );
        } else if (oran >= 80) {
          uyarilar.add(
            '$kategori hedefinin %${oran.toStringAsFixed(0)}\'ine ulaştın.',
          );
        }
      }
    });
    return uyarilar;
  }

  Map<String, double> get kategoriGiderleri {
    final Map<String, double> harita = {};
    for (final kayit in _kayitlar.where((k) => k.tip == IslemTipi.gider)) {
      harita[kayit.kategori] = (harita[kayit.kategori] ?? 0) + kayit.tutar;
    }
    return harita;
  }

  List<FinansKaydi> get filtrelenmisKayitlar {
    return _kayitlar.where((kayit) {
      if (_seciliTipFiltresi != null && kayit.tip != _seciliTipFiltresi) {
        return false;
      }
      if (_seciliKategori != 'Tümü' && kayit.kategori != _seciliKategori) {
        return false;
      }
      if (_aramaMetni.trim().isNotEmpty) {
        final q = _aramaMetni.toLowerCase();
        final baslikEslesme = kayit.baslik.toLowerCase().contains(q);
        final notEslesme = kayit.not.toLowerCase().contains(q);
        final kategoriEslesme = kayit.kategori.toLowerCase().contains(q);
        if (!baslikEslesme && !notEslesme && !kategoriEslesme) {
          return false;
        }
      }
      return true;
    }).toList()
      ..sort((a, b) => b.tarih.compareTo(a.tarih));
  }

  String? girisYap({
    required String eposta,
    required String sifre,
  }) {
    final normalizedEmail = eposta.trim().toLowerCase();
    for (final hesap in _kayitliHesaplar) {
      if (hesap.eposta.toLowerCase() == normalizedEmail) {
        if (hesap.sifre == sifre) {
          _kullaniciAdi = hesap.adSoyad;
          _aktifEposta = hesap.eposta;
          _aylikButceLimiti = hesap.aylikButceLimiti;
          notifyListeners();
          return null;
        }
        return 'Şifre hatalı. Kontrol edip tekrar dene.';
      }
    }

    final kullaniciParcasi = normalizedEmail.split('@').first;
    _aktifEposta = eposta.trim();
    if (kullaniciParcasi.isNotEmpty) {
      _kullaniciAdi = kullaniciParcasi[0].toUpperCase() +
          kullaniciParcasi.substring(1);
    }
    notifyListeners();
    return null;
  }

  String? kayitOlVeGirisYap({
    required String adSoyad,
    required String eposta,
    required String sifre,
    double? baslangicButceLimiti,
  }) {
    final temizAd = adSoyad.trim();
    final temizEposta = eposta.trim();
    final normalizedEmail = temizEposta.toLowerCase();

    final mevcutVarMi = _kayitliHesaplar.any(
      (h) => h.eposta.toLowerCase() == normalizedEmail,
    );
    if (mevcutVarMi) {
      return 'Bu e-posta adresiyle zaten bir hesap kayıtlı.';
    }

    final yeniLimit = (baslangicButceLimiti != null && baslangicButceLimiti > 0)
        ? baslangicButceLimiti
        : _aylikButceLimiti;

    _kayitliHesaplar.add(
      KullaniciHesabi(
        adSoyad: temizAd,
        eposta: temizEposta,
        sifre: sifre,
        aylikButceLimiti: yeniLimit,
      ),
    );

    _kayitlar.clear();
    _ekstraButceler.clear();
    _birikimHareketleri.clear();
    _seciliTipFiltresi = null;
    _seciliKategori = 'Tümü';
    _aramaMetni = '';

    _kullaniciAdi = temizAd;
    _aktifEposta = temizEposta;
    _aylikButceLimiti = yeniLimit;
    notifyListeners();
    return null;
  }

  void butceLimitiGuncelle(double yeniLimit) {
    if (yeniLimit > 0) {
      _aylikButceLimiti = yeniLimit;
      notifyListeners();
    }
  }

  void aylikButceLimitiGuncelle(double yeniLimit) =>
      butceLimitiGuncelle(yeniLimit);

  void tipFiltresiDegistir(IslemTipi? yeniTip) {
    _seciliTipFiltresi = yeniTip;
    notifyListeners();
  }

  void kategoriSec(String kategori) {
    _seciliKategori = kategori;
    notifyListeners();
  }

  void aramaGuncelle(String metin) {
    _aramaMetni = metin;
    notifyListeners();
  }

  void kayitEkle({
    required String baslik,
    required double tutar,
    required String kategori,
    required IslemTipi tip,
    required DateTime tarih,
    String not = '',
  }) {
    final yeniKayit = FinansKaydi(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      baslik: baslik.trim(),
      tutar: tutar,
      kategori: kategori,
      tip: tip,
      tarih: tarih,
      not: not.trim(),
    );
    _kayitlar.add(yeniKayit);
    notifyListeners();
  }

  void kayitGuncelle({
    required String id,
    required String baslik,
    required double tutar,
    required String kategori,
    required IslemTipi tip,
    required DateTime tarih,
    String not = '',
  }) {
    final index = _kayitlar.indexWhere((k) => k.id == id);
    if (index != -1) {
      _kayitlar[index] = _kayitlar[index].copyWith(
        baslik: baslik.trim(),
        tutar: tutar,
        kategori: kategori,
        tip: tip,
        tarih: tarih,
        not: not.trim(),
      );
      notifyListeners();
    }
  }

  void kayitSil(String id) {
    _kayitlar.removeWhere((k) => k.id == id);
    notifyListeners();
  }
}