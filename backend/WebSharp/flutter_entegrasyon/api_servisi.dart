// lib/services/api_servisi.dart
// pubspec.yaml -> dependencies: http: ^1.2.0
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/finans_kaydi.dart';

class ApiServisi {
  // Android emülatör: http://10.0.2.2:5000 | Web / Windows / iOS simülatör: http://localhost:5000
  static const String tabanUrl = 'http://localhost:5000';

  String? _token;
  bool get girisYapildi => _token != null;

  Map<String, String> get _basliklar => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  dynamic _coz(http.Response r) {
    if (r.statusCode >= 200 && r.statusCode < 300) {
      return r.body.isEmpty ? null : jsonDecode(utf8.decode(r.bodyBytes));
    }
    String mesaj = 'Sunucu hatası (${r.statusCode})';
    try {
      final j = jsonDecode(utf8.decode(r.bodyBytes));
      mesaj = j['title'] ?? mesaj;
    } catch (_) {}
    throw Exception(mesaj);
  }

  // ---------- Kimlik doğrulama ----------
  Future<void> girisYap(String kullanici, String sifre, {bool oturumAcikTut = true}) async {
    final r = await http.post(
      Uri.parse('$tabanUrl/api/auth/giris?oturumAcikTut=$oturumAcikTut'),
      headers: _basliklar,
      body: jsonEncode({'kullaniciAdiVeyaEposta': kullanici, 'sifre': sifre}),
    );
    _token = _coz(r)['token'];
  }

  Future<void> demoGiris() async {
    final r = await http.post(Uri.parse('$tabanUrl/api/auth/demo'), headers: _basliklar);
    _token = _coz(r)['token'];
  }

  void cikisYap() => _token = null;

  // ---------- Kayıtlar ----------
  Future<List<FinansKaydi>> kayitlariGetir({String? kategori, String? arama}) async {
    final uri = Uri.parse('$tabanUrl/api/kayitlar').replace(queryParameters: {
      if (kategori != null && kategori != 'Tümü') 'kategori': kategori,
      if (arama != null && arama.trim().isNotEmpty) 'arama': arama.trim(),
    });
    final liste = _coz(await http.get(uri, headers: _basliklar)) as List;
    return liste.map((e) => finansKaydiFromJson(e)).toList();
  }

  Future<FinansKaydi> kayitEkle({
    required String baslik,
    required double tutar,
    required String kategori,
    required IslemTipi tip,
    String not = '',
  }) async {
    final r = await http.post(
      Uri.parse('$tabanUrl/api/kayitlar'),
      headers: _basliklar,
      body: jsonEncode({'baslik': baslik, 'tutar': tutar, 'kategori': kategori, 'tip': tip.name, 'not': not}),
    );
    return finansKaydiFromJson(_coz(r));
  }

  Future<FinansKaydi> kayitGuncelle(FinansKaydi k) async {
    final r = await http.put(
      Uri.parse('$tabanUrl/api/kayitlar/${k.id}'),
      headers: _basliklar,
      body: jsonEncode(finansKaydiToJson(k)),
    );
    return finansKaydiFromJson(_coz(r));
  }

  Future<void> kayitSil(String id) async {
    _coz(await http.delete(Uri.parse('$tabanUrl/api/kayitlar/$id'), headers: _basliklar));
  }

  // ---------- Bütçe ----------
  /// toplamGelir, toplamGider, netBakiye, aylikButceLimiti, butceKullanimOrani,
  /// alarmSeviyesi ("guvenli" | "uyari" | "kritik"), alarmMesaji, kategoriGiderleri
  Future<Map<String, dynamic>> butceOzeti() async {
    return _coz(await http.get(Uri.parse('$tabanUrl/api/butce/ozet'), headers: _basliklar));
  }

  Future<void> butceLimitiGuncelle(double limit) async {
    _coz(await http.put(
      Uri.parse('$tabanUrl/api/butce/limit'),
      headers: _basliklar,
      body: jsonEncode({'aylikButceLimiti': limit}),
    ));
  }
}

// ---------- JSON dönüşümleri (FinansKaydi modeline dokunmadan) ----------
FinansKaydi finansKaydiFromJson(Map<String, dynamic> j) => FinansKaydi(
      id: j['id'] as String,
      baslik: j['baslik'] as String,
      tutar: (j['tutar'] as num).toDouble(),
      kategori: j['kategori'] as String,
      tip: IslemTipi.values.byName(j['tip'] as String),
      tarih: DateTime.parse(j['tarih'] as String).toLocal(),
      not: (j['not'] as String?) ?? '',
    );

Map<String, dynamic> finansKaydiToJson(FinansKaydi k) => {
      'baslik': k.baslik,
      'tutar': k.tutar,
      'kategori': k.kategori,
      'tip': k.tip.name,
      'not': k.not,
      'tarih': k.tarih.toUtc().toIso8601String(),
    };
