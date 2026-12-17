import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:flutter_application_1/models/finans_kaydi.dart';

/// Sunucudan dönen hata. Mesajı doğrudan kullanıcıya gösterilebilir.
class ApiHatasi implements Exception {
  final String mesaj;
  final int? durumKodu;
  const ApiHatasi(this.mesaj, {this.durumKodu});

  @override
  String toString() => mesaj;
}

/// WebSharp ASP.NET Core API ile konuşan servis.
class ApiServisi {
  /// Backend adresi.
  /// - Windows / Web (Chrome) / iOS simülatör: http://localhost:5000
  /// - Android emülatör: http://10.0.2.2:5000
  /// - Gerçek telefon: bilgisayarın yerel IP'si, ör. http://192.168.1.20:5000
  ///
  /// Gerçek telefonda denemek için main() içinde ayarla:
  /// `ApiServisi.ozelTabanUrl = 'http://192.168.1.20:5000';`
  static String? ozelTabanUrl;

  static String get tabanUrl {
    if (ozelTabanUrl != null) return ozelTabanUrl!;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000';
    }
    return 'http://localhost:5000';
  }

  static const _zamanAsimi = Duration(seconds: 15);

  String? _token;
  bool get girisYapildi => _token != null;

  Map<String, String> get _basliklar => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Uri _uri(String yol, [Map<String, String>? sorgu]) =>
      Uri.parse('$tabanUrl$yol').replace(queryParameters: sorgu);

  Future<dynamic> _istek(Future<http.Response> Function() gonder) async {
    final http.Response r;
    try {
      r = await gonder().timeout(_zamanAsimi);
    } on TimeoutException {
      throw const ApiHatasi('Sunucu yanıt vermedi. Backend çalışıyor mu?');
    } catch (_) {
      throw ApiHatasi(
          'Sunucuya bağlanılamadı ($tabanUrl). Visual Studio\'da backend\'i çalıştırdığından emin ol.');
    }

    final govde = r.bodyBytes.isEmpty ? null : utf8.decode(r.bodyBytes);
    if (r.statusCode >= 200 && r.statusCode < 300) {
      return govde == null || govde.isEmpty ? null : jsonDecode(govde);
    }

    if (r.statusCode == 401 && _token != null) {
      _token = null;
      throw const ApiHatasi('Oturum süresi doldu, lütfen tekrar giriş yap.',
          durumKodu: 401);
    }

    var mesaj = 'Sunucu hatası (${r.statusCode})';
    try {
      final j = jsonDecode(govde ?? '');
      if (j is Map) {
        final hatalar = j['errors'];
        if (hatalar is Map && hatalar.isNotEmpty) {
          final ilk = hatalar.values.first;
          mesaj = ilk is List && ilk.isNotEmpty ? '${ilk.first}' : mesaj;
        } else if (j['title'] != null) {
          mesaj = '${j['title']}';
        }
      }
    } catch (_) {}
    throw ApiHatasi(mesaj, durumKodu: r.statusCode);
  }

  // ---------- Kimlik doğrulama ----------

  /// Başarılıysa kullanıcı bilgisini döner (kullaniciAdi, adSoyad, aylikButceLimiti...).
  Future<Map<String, dynamic>> girisYap(String kullanici, String sifre,
      {bool oturumAcikTut = true}) async {
    final j = await _istek(() => http.post(
          _uri('/api/auth/giris', {'oturumAcikTut': '$oturumAcikTut'}),
          headers: _basliklar,
          body: jsonEncode(
              {'kullaniciAdiVeyaEposta': kullanici, 'sifre': sifre}),
        ));
    _token = j['token'] as String;
    return Map<String, dynamic>.from(j['kullanici'] as Map);
  }

  Future<Map<String, dynamic>> demoGiris() async {
    final j = await _istek(
        () => http.post(_uri('/api/auth/demo'), headers: _basliklar));
    _token = j['token'] as String;
    return Map<String, dynamic>.from(j['kullanici'] as Map);
  }

  void cikisYap() => _token = null;

  // ---------- Kayıtlar ----------

  Future<List<FinansKaydi>> kayitlariGetir() async {
    final liste = await _istek(
        () => http.get(_uri('/api/kayitlar'), headers: _basliklar)) as List;
    return liste
        .map((e) => FinansKaydiJson.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<FinansKaydi> kayitEkle({
    required String baslik,
    required double tutar,
    required String kategori,
    required IslemTipi tip,
    String not = '',
  }) async {
    final j = await _istek(() => http.post(
          _uri('/api/kayitlar'),
          headers: _basliklar,
          body: jsonEncode({
            'baslik': baslik,
            'tutar': tutar,
            'kategori': kategori,
            'tip': tip.name,
            'not': not,
          }),
        ));
    return FinansKaydiJson.fromJson(Map<String, dynamic>.from(j));
  }

  Future<FinansKaydi> kayitGuncelle(FinansKaydi k) async {
    final j = await _istek(() => http.put(
          _uri('/api/kayitlar/${k.id}'),
          headers: _basliklar,
          body: jsonEncode(k.toJson()),
        ));
    return FinansKaydiJson.fromJson(Map<String, dynamic>.from(j));
  }

  Future<void> kayitSil(String id) async {
    await _istek(
        () => http.delete(_uri('/api/kayitlar/$id'), headers: _basliklar));
  }

  // ---------- Bütçe ----------

  /// toplamGelir, toplamGider, netBakiye, aylikButceLimiti, butceKullanimOrani,
  /// alarmSeviyesi ("guvenli" | "uyari" | "kritik"), alarmMesaji, kategoriGiderleri
  Future<Map<String, dynamic>> butceOzeti() async {
    final j = await _istek(
        () => http.get(_uri('/api/butce/ozet'), headers: _basliklar));
    return Map<String, dynamic>.from(j);
  }

  Future<void> butceLimitiGuncelle(double limit) async {
    await _istek(() => http.put(
          _uri('/api/butce/limit'),
          headers: _basliklar,
          body: jsonEncode({'aylikButceLimiti': limit}),
        ));
  }
}
