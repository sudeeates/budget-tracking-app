import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/models/finans_kaydi.dart';
import 'package:flutter_application_1/services/api_servisi.dart';

/// Uygulamanın durumu. Veriler artık WebSharp backend'inden gelir:
/// kayıtlar /api/kayitlar, toplamlar ve alarm /api/butce/ozet uç noktasından.
/// Arama ve kategori filtresi anında çalışsın diye cihazda yapılır.
class ButceController extends ChangeNotifier {
  ButceController({ApiServisi? api}) : _api = api ?? ApiServisi();

  final ApiServisi _api;

  final List<String> kategoriler = const [
    'Tümü',
    'Kira & Fatura',
    'Mutfak & Gıda',
    'Ulaşım',
    'Eğitim',
    'Eğlence',
    'Gelir / Burs',
  ];

  String _seciliKategori = 'Tümü';
  String _aramaMetni = '';

  List<FinansKaydi> _kayitlar = [];

  // Sunucudaki bütçe özeti (içinde bulunulan ay)
  double _toplamGelir = 0;
  double _toplamGider = 0;
  double _netBakiye = 0;
  double _aylikButceLimiti = 5000.0;
  double _butceKullanimOrani = 0;
  ButceAlarmSeviyesi _alarmSeviyesi = ButceAlarmSeviyesi.guvenli;
  String _alarmMesaji = '';
  Map<String, double> _kategoriGiderleri = {};

  bool _yukleniyor = false;
  String? _hata;

  // ---------- Getter'lar (ekranlar bunları kullanır) ----------
  String get seciliKategori => _seciliKategori;
  String get aramaMetni => _aramaMetni;
  double get aylikButceLimiti => _aylikButceLimiti;
  List<FinansKaydi> get tumKayitlar => List.unmodifiable(_kayitlar);
  double get toplamGelir => _toplamGelir;
  double get toplamGider => _toplamGider;
  double get netBakiye => _netBakiye;
  double get butceKullanimOrani => _butceKullanimOrani;
  ButceAlarmSeviyesi get alarmSeviyesi => _alarmSeviyesi;
  String get alarmMesaji => _alarmMesaji;
  Map<String, double> get kategoriGiderleri => _kategoriGiderleri;
  bool get yukleniyor => _yukleniyor;
  String? get hata => _hata;
  bool get girisYapildi => _api.girisYapildi;

  List<FinansKaydi> get filtrelenmisKayitlar {
    final aranan = _aramaMetni.trim().toLowerCase();
    return _kayitlar.where((kayit) {
      final katUygun =
          _seciliKategori == 'Tümü' || kayit.kategori == _seciliKategori;
      final araUygun = aranan.isEmpty ||
          kayit.baslik.toLowerCase().contains(aranan) ||
          kayit.kategori.toLowerCase().contains(aranan) ||
          kayit.not.toLowerCase().contains(aranan);
      return katUygun && araUygun;
    }).toList();
  }

  // ---------- Oturum ----------

  /// Giriş başarılıysa kullanıcı bilgisini döner, hatalıysa [ApiHatasi] fırlatır.
  Future<Map<String, dynamic>> girisYap(String kullanici, String sifre,
      {bool oturumAcikTut = true}) async {
    final bilgi = await _api.girisYap(kullanici, sifre,
        oturumAcikTut: oturumAcikTut);
    await yenile();
    return bilgi;
  }

  Future<Map<String, dynamic>> demoGiris() async {
    final bilgi = await _api.demoGiris();
    await yenile();
    return bilgi;
  }

  void cikisYap() {
    _api.cikisYap();
    _kayitlar = [];
    _seciliKategori = 'Tümü';
    _aramaMetni = '';
    _ozetUygula(const {});
    notifyListeners();
  }

  // ---------- Veri yükleme ----------

  /// Kayıtları ve bütçe özetini sunucudan yeniden çeker.
  Future<void> yenile() async {
    _yukleniyor = true;
    _hata = null;
    notifyListeners();
    try {
      final sonuc =
          await Future.wait([_api.kayitlariGetir(), _api.butceOzeti()]);
      _kayitlar = sonuc[0] as List<FinansKaydi>;
      _ozetUygula(sonuc[1] as Map<String, dynamic>);
    } on ApiHatasi catch (e) {
      _hata = e.mesaj;
      rethrow;
    } finally {
      _yukleniyor = false;
      notifyListeners();
    }
  }

  void _ozetUygula(Map<String, dynamic> o) {
    double sayi(String anahtar, [double varsayilan = 0]) =>
        (o[anahtar] as num?)?.toDouble() ?? varsayilan;

    _toplamGelir = sayi('toplamGelir');
    _toplamGider = sayi('toplamGider');
    _netBakiye = sayi('netBakiye');
    _aylikButceLimiti = sayi('aylikButceLimiti', 5000);
    _butceKullanimOrani = sayi('butceKullanimOrani');
    _alarmSeviyesi = ButceAlarmSeviyesi.values.firstWhere(
      (s) => s.name == o['alarmSeviyesi'],
      orElse: () => ButceAlarmSeviyesi.guvenli,
    );
    _alarmMesaji = (o['alarmMesaji'] as String?) ?? '';
    _kategoriGiderleri = {
      for (final k in (o['kategoriGiderleri'] as List?) ?? const [])
        (k as Map)['kategori'] as String: (k['tutar'] as num).toDouble(),
    };
  }

  // ---------- Filtreler (cihazda) ----------

  void kategoriSec(String kategori) {
    if (_seciliKategori == kategori) return;
    _seciliKategori = kategori;
    notifyListeners();
  }

  void aramaGuncelle(String metin) {
    if (_aramaMetni == metin) return;
    _aramaMetni = metin;
    notifyListeners();
  }

  // ---------- Sunucuya yazan işlemler ----------
  // Hepsi hata durumunda [ApiHatasi] fırlatır; ekran bunu SnackBar ile gösterir.

  Future<void> butceLimitiGuncelle(double yeniLimit) async {
    if (yeniLimit <= 0) return;
    await _api.butceLimitiGuncelle(yeniLimit);
    await yenile();
  }

  Future<void> kayitEkle({
    required String baslik,
    required double tutar,
    required String kategori,
    required IslemTipi tip,
    String not = '',
  }) async {
    await _api.kayitEkle(
      baslik: baslik.trim(),
      tutar: tutar,
      kategori: kategori,
      tip: tip,
      not: not.trim(),
    );
    await yenile();
  }

  Future<void> kayitGuncelle(FinansKaydi guncelKayit) async {
    await _api.kayitGuncelle(guncelKayit);
    await yenile();
  }

  Future<void> kayitSil(String id) async {
    await _api.kayitSil(id);
    await yenile();
  }
}
