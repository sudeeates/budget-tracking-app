import 'package:flutter/material.dart';
import '../../models/finans_kaydi.dart';
import '../../state/butce_controller.dart';
import '../../widgets/butce_grafikleri.dart';
import 'giris_ekrani.dart';

class AnaPanelEkrani extends StatefulWidget {
  final ButceController controller;
  final String kullaniciAdi;

  const AnaPanelEkrani({
    super.key,
    required this.controller,
    required this.kullaniciAdi,
  });

  @override
  State<AnaPanelEkrani> createState() => _AnaPanelEkraniState();
}

class _AnaPanelEkraniState extends State<AnaPanelEkrani> {
  int _seciliSekme = 0;

  ButceController get _ctrl => widget.controller;

  String _tarihFormatla(DateTime d) {
    final gun = d.day.toString().padLeft(2, '0');
    final ay = d.month.toString().padLeft(2, '0');
    return '$gun.$ay.${d.year}';
  }

  Color _alarmRengiGetir(ButceAlarmSeviyesi seviye) {
    switch (seviye) {
      case ButceAlarmSeviyesi.kritik:
        return const Color(0xFFEF4444);
      case ButceAlarmSeviyesi.uyari:
        return const Color(0xFFFACC15);
      case ButceAlarmSeviyesi.guvenli:
        return const Color(0xFF22C55E);
    }
  }

  String _alarmRozetMetniGetir(ButceAlarmSeviyesi seviye) {
    switch (seviye) {
      case ButceAlarmSeviyesi.kritik:
        return 'KRİTİK ALARM';
      case ButceAlarmSeviyesi.uyari:
        return 'SARI ALARM';
      case ButceAlarmSeviyesi.guvenli:
        return 'GÜVENLİ';
    }
  }

  String _alarmBasligiGetir(ButceAlarmSeviyesi seviye) {
    switch (seviye) {
      case ButceAlarmSeviyesi.kritik:
        return 'Bütçe Limiti Aşıldı';
      case ButceAlarmSeviyesi.uyari:
        return 'Bütçe Limitine Yaklaşıldı';
      case ButceAlarmSeviyesi.guvenli:
        return 'Bütçe Kullanımı Güvenli';
    }
  }

  IconData _alarmIkonuGetir(ButceAlarmSeviyesi seviye) {
    switch (seviye) {
      case ButceAlarmSeviyesi.kritik:
        return Icons.gpp_bad_rounded;
      case ButceAlarmSeviyesi.uyari:
        return Icons.warning_amber_rounded;
      case ButceAlarmSeviyesi.guvenli:
        return Icons.verified_user_rounded;
    }
  }

  void _islemSonrasiAlarmBildirimiGoster() {
    final seviye = _ctrl.alarmSeviyesi;
    final katUyarilari = _ctrl.kategoriUyarilari;

    if (seviye == ButceAlarmSeviyesi.guvenli && katUyarilari.isEmpty) {
      return;
    }

    final kritikMi = seviye == ButceAlarmSeviyesi.kritik;
    final renk = seviye == ButceAlarmSeviyesi.guvenli
        ? const Color(0xFFFACC15)
        : _alarmRengiGetir(seviye);
    final mesaj = seviye != ButceAlarmSeviyesi.guvenli
        ? _ctrl.alarmMesaji
        : katUyarilari.first;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor:
              kritikMi ? const Color(0xFF991B1B) : const Color(0xFF854D0E),
          duration: const Duration(seconds: 4),
          action: kritikMi
              ? SnackBarAction(
                  label: 'Ekstra Bütçe',
                  textColor: Colors.white,
                  onPressed: _ekstraButceDialogAc,
                )
              : null,
          content: Row(
            children: [
              Icon(_alarmIkonuGetir(seviye), color: renk),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  mesaj,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }

  void _kumbaraEkleDialogAc() {
    final tutarController = TextEditingController();
    final baslikController = TextEditingController(text: 'Kumbara Katkısı');

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.savings_rounded, color: Color(0xFF1696B4)),
              SizedBox(width: 8),
              Text('Kumbaraya Para Koy'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: tutarController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Eklenecek Tutar (₺)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: baslikController,
                decoration: const InputDecoration(
                  labelText: 'Açıklama (örn. Acil Fon, Tatil, Laptop)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('İptal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF112D46),
              ),
              onPressed: () {
                final tutar = double.tryParse(
                  tutarController.text.trim().replaceAll(',', '.'),
                );
                if (tutar != null && tutar > 0) {
                  _ctrl.kumbarayaEkle(
                    tutar: tutar,
                    baslik: baslikController.text,
                  );
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Kumbaraya Ekle'),
            ),
          ],
        );
      },
    );
  }

  void _birikimHedefiDialogAc() {
    final hedefController = TextEditingController(
      text: _ctrl.birikimHedefi.toStringAsFixed(0),
    );

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Kumbara Hedefini Düzenle'),
          content: TextField(
            controller: hedefController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Hedef Birikim Tutarı (₺)',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('İptal'),
            ),
            FilledButton(
              onPressed: () {
                final yeniHedef = double.tryParse(
                  hedefController.text.trim().replaceAll(',', '.'),
                );
                if (yeniHedef != null && yeniHedef > 0) {
                  _ctrl.birikimHedefiGuncelle(yeniHedef);
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Kaydet'),
            ),
          ],
        );
      },
    );
  }

  void _ekstraButceDialogAc() {
    final tutarController = TextEditingController();
    final aciklamaController =
        TextEditingController(text: 'Beklenmedik harcama desteği');

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Ekstra Bütçe Tanımla'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Temel aylık limitini değiştirmeden beklenmedik durumlar için ek bütçe tanımlayabilirsin.',
                style: TextStyle(fontSize: 12.5, color: Color(0xFF5B6B7C)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: tutarController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Ekstra Bütçe Tutarı (₺)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: aciklamaController,
                decoration: const InputDecoration(
                  labelText: 'Açıklama (örn. Sağlık, Sınav, Misafir)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('İptal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF112D46),
              ),
              onPressed: () {
                final tutar = double.tryParse(
                  tutarController.text.trim().replaceAll(',', '.'),
                );
                if (tutar != null && tutar > 0) {
                  _ctrl.ekstraButceEkle(
                    tutar: tutar,
                    aciklama: aciklamaController.text,
                  );
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Ekstra Bütçe Ekle'),
            ),
          ],
        );
      },
    );
  }

  Future<String?> _yeniKategoriDialogAc() async {
    final katController = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Yeni Kategori Oluştur'),
          content: TextField(
            controller: katController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Kategori Adı (örn. Sağlık, Giyim)',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('İptal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF112D46),
              ),
              onPressed: () {
                final ad = katController.text.trim();
                if (ad.isNotEmpty) {
                  _ctrl.ozelKategoriEkle(ad);
                  Navigator.pop(ctx, ad);
                }
              },
              child: const Text('Ekle'),
            ),
          ],
        );
      },
    );
  }

  void _islemFormuAc({FinansKaydi? mevcutKayit}) {
    final duzenlemeModu = mevcutKayit != null;
    final baslikController =
        TextEditingController(text: mevcutKayit?.baslik ?? '');
    final tutarController = TextEditingController(
      text: mevcutKayit != null ? mevcutKayit.tutar.toStringAsFixed(0) : '',
    );
    final notController = TextEditingController(text: mevcutKayit?.not ?? '');

    IslemTipi seciliTip = mevcutKayit?.tip ?? IslemTipi.gider;

    List<String> giderKategorileriniGetir() => _ctrl.kategoriler
        .where((k) => k != 'Tümü' && k != 'Gelir / Burs')
        .toList();

    var giderKategorileri = giderKategorileriniGetir();
    String seciliKategori = mevcutKayit != null
        ? mevcutKayit.kategori
        : (giderKategorileri.isNotEmpty ? giderKategorileri.first : 'Diğer');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            giderKategorileri = giderKategorileriniGetir();
            if (seciliTip == IslemTipi.gelir) {
              seciliKategori = 'Gelir / Burs';
            } else if (!giderKategorileri.contains(seciliKategori)) {
              seciliKategori = giderKategorileri.first;
            }

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      duzenlemeModu ? 'İşlemi Düzenle' : 'Yeni İşlem Kaydı',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF112D46),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SegmentedButton<IslemTipi>(
                      segments: const [
                        ButtonSegment(
                          value: IslemTipi.gider,
                          label: Text('Gider'),
                          icon: Icon(Icons.remove_circle_outline),
                        ),
                        ButtonSegment(
                          value: IslemTipi.gelir,
                          label: Text('Gelir'),
                          icon: Icon(Icons.add_circle_outline),
                        ),
                      ],
                      selected: {seciliTip},
                      onSelectionChanged: (yeni) {
                        setModalState(() {
                          seciliTip = yeni.first;
                          seciliKategori = seciliTip == IslemTipi.gelir
                              ? 'Gelir / Burs'
                              : giderKategorileri.first;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: baslikController,
                      decoration: const InputDecoration(
                        labelText: 'Başlık / Açıklama',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: tutarController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Tutar (₺)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (seciliTip == IslemTipi.gider)
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: seciliKategori,
                              decoration: const InputDecoration(
                                labelText: 'Kategori',
                                border: OutlineInputBorder(),
                              ),
                              items: giderKategorileri.map((k) {
                                final tema =
                                    ButceController.kategoriTemasiGetir(k);
                                return DropdownMenuItem(
                                  value: k,
                                  child: Row(
                                    children: [
                                      Icon(
                                        tema.ikon,
                                        size: 18,
                                        color: tema.vurgu,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(k),
                                    ],
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setModalState(() => seciliKategori = val);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filledTonal(
                            tooltip: 'Yeni Kategori Ekle',
                            onPressed: () async {
                              final yeniAd = await _yeniKategoriDialogAc();
                              if (yeniAd != null) {
                                setModalState(() {
                                  giderKategorileri =
                                      giderKategorileriniGetir();
                                  seciliKategori = yeniAd;
                                });
                              }
                            },
                            icon: const Icon(Icons.add),
                          ),
                        ],
                      )
                    else
                      InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Kategori',
                          border: OutlineInputBorder(),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              ButceController.kategoriSemboluGetir(
                                'Gelir / Burs',
                              ),
                              size: 18,
                              color: const Color(0xFF0D9488),
                            ),
                            const SizedBox(width: 8),
                            const Text('Gelir / Burs'),
                          ],
                        ),
                      ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: notController,
                      decoration: const InputDecoration(
                        labelText: 'Not (isteğe bağlı)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF112D46),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        final baslik = baslikController.text.trim();
                        final tutar = double.tryParse(
                          tutarController.text.trim().replaceAll(',', '.'),
                        );
                        if (baslik.isEmpty || tutar == null || tutar <= 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                  'Geçerli bir başlık ve 0\'dan büyük tutar gir.'),
                            ),
                          );
                          return;
                        }

                        if (duzenlemeModu) {
                          _ctrl.kayitGuncelle(
                            id: mevcutKayit.id,
                            baslik: baslik,
                            tutar: tutar,
                            kategori: seciliKategori,
                            tip: seciliTip,
                            tarih: mevcutKayit.tarih,
                            not: notController.text.trim(),
                          );
                        } else {
                          _ctrl.kayitEkle(
                            baslik: baslik,
                            tutar: tutar,
                            kategori: seciliKategori,
                            tip: seciliTip,
                            tarih: DateTime.now(),
                            not: notController.text.trim(),
                          );
                        }
                        Navigator.pop(ctx);
                        if (seciliTip == IslemTipi.gider) {
                          _islemSonrasiAlarmBildirimiGoster();
                        }
                      },
                      child: Text(duzenlemeModu ? 'Güncelle' : 'Kaydet'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _butceLimitiAyarlaDialog() {
    final controller = TextEditingController(
      text: _ctrl.temelButceLimiti.toStringAsFixed(0),
    );

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Aylık Bütçe Limiti'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: controller,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Temel Limit Tutarı (₺)',
                  border: OutlineInputBorder(),
                ),
              ),
              if (_ctrl.toplamEkstraButce > 0) ...[
                const SizedBox(height: 10),
                Text(
                  'Aktif Ekstra Bütçe: +${_ctrl.toplamEkstraButce.toStringAsFixed(0)} ₺',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1696B4),
                  ),
                ),
              ],
            ],
          ),
          actions: [
            if (_ctrl.toplamEkstraButce > 0)
              TextButton(
                onPressed: () {
                  _ctrl.ekstraButceleriSifirla();
                  Navigator.pop(ctx);
                },
                child: const Text('Ekstrayı Sıfırla'),
              ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('İptal'),
            ),
            FilledButton(
              onPressed: () {
                final yeniLimit = double.tryParse(
                  controller.text.trim().replaceAll(',', '.'),
                );
                if (yeniLimit != null && yeniLimit > 0) {
                  _ctrl.butceLimitiGuncelle(yeniLimit);
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Kaydet'),
            ),
          ],
        );
      },
    );
  }

  void _kayitDetayDialog(FinansKaydi kayit) {
    final isGelir = kayit.tip == IslemTipi.gelir;
    final tema = ButceController.kategoriTemasiGetir(kayit.kategori);

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(tema.ikon, color: tema.vurgu),
              const SizedBox(width: 8),
              Expanded(child: Text(kayit.baslik)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tür: ${isGelir ? 'Gelir' : 'Gider'}'),
              const SizedBox(height: 4),
              Text(
                'Tutar: ${isGelir ? '+' : '-'}${kayit.tutar.toStringAsFixed(2)} ₺',
              ),
              const SizedBox(height: 4),
              Text('Kategori: ${kayit.kategori}'),
              const SizedBox(height: 4),
              Text('Tarih: ${_tarihFormatla(kayit.tarih)}'),
              if (kayit.not.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text('Not: ${kayit.not}'),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                _islemFormuAc(mevcutKayit: kayit);
              },
              child: const Text('Düzenle'),
            ),
            TextButton(
              onPressed: () {
                _ctrl.kayitSil(kayit.id);
                Navigator.pop(ctx);
              },
              child: const Text('Sil'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Tamam'),
            ),
          ],
        );
      },
    );
  }

  void _cikisYap() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => GirisEkrani(controller: _ctrl),
      ),
    );
  }

  Widget _ozetKartOlustur() {
    final barDegeri = _ctrl.butceKullanimOrani.clamp(0.0, 1.0);
    final seviye = _ctrl.alarmSeviyesi;
    final alarmRenk = _alarmRengiGetir(seviye);
    final kullanimYuzdesi = (_ctrl.butceKullanimOrani * 100).toStringAsFixed(0);
    final katUyarilari = _ctrl.kategoriUyarilari;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF112D46),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Görsel Bütçe Özeti',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: alarmRenk.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: alarmRenk),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_alarmIkonuGetir(seviye), size: 14, color: alarmRenk),
                    const SizedBox(width: 5),
                    Text(
                      '${_alarmRozetMetniGetir(seviye)} • %$kullanimYuzdesi',
                      style: TextStyle(
                        color: alarmRenk,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${_ctrl.netBakiye.toStringAsFixed(2)} ₺',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _BakiyeKutusu(
                  baslik: 'Toplam Gelir',
                  deger: '+${_ctrl.toplamGelir.toStringAsFixed(0)} ₺',
                  renk: Colors.tealAccent.shade200,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _BakiyeKutusu(
                  baslik: 'Toplam Gider',
                  deger: '-${_ctrl.toplamGider.toStringAsFixed(0)} ₺',
                  renk: Colors.redAccent.shade100,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _BakiyeKutusu(
                  baslik: 'Kumbara',
                  deger: '${_ctrl.toplamBirikim.toStringAsFixed(0)} ₺',
                  renk: Colors.amberAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  _ctrl.toplamEkstraButce > 0
                      ? 'Limit: ${_ctrl.temelButceLimiti.toStringAsFixed(0)} + ${_ctrl.toplamEkstraButce.toStringAsFixed(0)} Ekstra'
                      : 'Aylık Bütçe Limiti: ${_ctrl.aylikButceLimiti.toStringAsFixed(0)} ₺',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: _ekstraButceDialogAc,
                    child: const Text(
                      '+ Ekstra',
                      style: TextStyle(
                        color: Colors.amberAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  InkWell(
                    onTap: _butceLimitiAyarlaDialog,
                    child: const Text(
                      'Düzenle',
                      style: TextStyle(
                        color: Colors.lightBlueAccent,
                        fontSize: 12,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: barDegeri,
              minHeight: 12,
              backgroundColor: Colors.white24,
              valueColor: AlwaysStoppedAnimation<Color>(alarmRenk),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: alarmRenk.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: alarmRenk,
                width: 1.4,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: alarmRenk.withValues(alpha: 0.24),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _alarmIkonuGetir(seviye),
                        color: alarmRenk,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _alarmBasligiGetir(seviye),
                            style: TextStyle(
                              color: alarmRenk,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _ctrl.alarmMesaji,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (seviye == ButceAlarmSeviyesi.kritik) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _ekstraButceDialogAc,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white70),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                      icon: const Icon(Icons.add_circle_outline, size: 16),
                      label: const Text(
                        'Ekstra Bütçe Ekle',
                        style: TextStyle(fontSize: 12.5),
                      ),
                    ),
                  ),
                ],
                if (katUyarilari.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    '• ${katUyarilari.first}',
                    style: const TextStyle(
                      color: Colors.amberAccent,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _planlananDagilimKarti() {
    final aktifLimit = _ctrl.aylikButceLimiti;
    final giderler = _ctrl.kategoriGiderleri;

    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE2E5EC)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Planlanan vs. Gerçekleşen Model',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF112D46),
                  ),
                ),
                Text(
                  '35/25/15/15/10',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF5B6B7C),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 102,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: ButceController.planlananDagilimYuzdeleri.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, idx) {
                  final entry = ButceController.planlananDagilimYuzdeleri.entries
                      .elementAt(idx);
                  final kategori = entry.key;
                  final hedefYuzde = entry.value;
                  final tema = ButceController.kategoriTemasiGetir(kategori);
                  final hedefTutar = aktifLimit * (hedefYuzde / 100);
                  final harcanan = kategori == 'Tasarruf'
                      ? _ctrl.toplamBirikim
                      : (giderler[kategori] ?? 0.0);

                  return Container(
                    width: 112,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: tema.arkaPlan,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: tema.cerceve, width: 1.4),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.8),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            tema.ikon,
                            size: 22,
                            color: tema.vurgu,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          kategori,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        Text(
                          '%${hedefYuzde.toStringAsFixed(0)} • ${harcanan.toStringAsFixed(0)}/${hedefTutar.toStringAsFixed(0)}₺',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: tema.vurgu,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            ...ButceController.planlananDagilimYuzdeleri.entries.map((entry) {
              final kategori = entry.key;
              final hedefYuzde = entry.value;
              final tema = ButceController.kategoriTemasiGetir(kategori);
              final hedefTutar = aktifLimit * (hedefYuzde / 100);
              final harcanan = kategori == 'Tasarruf'
                  ? _ctrl.toplamBirikim
                  : (giderler[kategori] ?? 0.0);
              final oran =
                  hedefTutar > 0 ? (harcanan / hedefTutar).clamp(0.0, 1.0) : 0.0;
              final astiMi = kategori != 'Tasarruf' && harcanan > hedefTutar;

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              tema.ikon,
                              size: 16,
                              color: tema.vurgu,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '$kategori (Hedef %${hedefYuzde.toStringAsFixed(0)})',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${harcanan.toStringAsFixed(0)} / ${hedefTutar.toStringAsFixed(0)} ₺',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: astiMi
                                ? const Color(0xFFDC2626)
                                : const Color(0xFF475569),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: oran,
                        minHeight: 7,
                        backgroundColor: const Color(0xFFE2E8F0),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          astiMi ? const Color(0xFFEF4444) : tema.vurgu,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _genelBakisSekmesi() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 92),
      children: [
        _ozetKartOlustur(),
        const SizedBox(height: 14),
        _planlananDagilimKarti(),
        const SizedBox(height: 14),
        KategoriDagilimKarti(
          kategoriGiderleri: _ctrl.kategoriGiderleri,
          toplamGider: _ctrl.toplamGider,
        ),
        const SizedBox(height: 14),
        GelirGiderKarsilastirmaKarti(
          toplamGelir: _ctrl.toplamGelir,
          toplamGider: _ctrl.toplamGider,
        ),
      ],
    );
  }

  Widget _islemlerSekmesi() {
    final liste = _ctrl.filtrelenmisKayitlar;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 92),
      children: [
        TextField(
          onChanged: _ctrl.aramaGuncelle,
          decoration: InputDecoration(
            hintText: 'Başlık, kategori veya not ara...',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Colors.white,
            isDense: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFE2E5EC)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFE2E5EC)),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 98,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _ctrl.kategoriler.length + 1,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              if (index == _ctrl.kategoriler.length) {
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () async {
                    final yeni = await _yeniKategoriDialogAc();
                    if (yeni != null) {
                      _ctrl.kategoriSec(yeni);
                    }
                  },
                  child: Container(
                    width: 96,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFCBD5E1),
                        style: BorderStyle.solid,
                        width: 1.4,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF94A3B8),
                              width: 1.3,
                            ),
                          ),
                          child: const Icon(
                            Icons.add_rounded,
                            size: 20,
                            color: Color(0xFF475569),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Kategori Ekle',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final kat = _ctrl.kategoriler[index];
              final secili = kat == _ctrl.seciliKategori;
              final tema = ButceController.kategoriTemasiGetir(kat);

              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _ctrl.kategoriSec(kat),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 106,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: tema.arkaPlan,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: secili ? tema.vurgu : tema.cerceve,
                      width: secili ? 2.2 : 1.3,
                    ),
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                tema.ikon,
                                size: 24,
                                color: tema.vurgu,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              kat,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight:
                                    secili ? FontWeight.bold : FontWeight.w600,
                                color: const Color(0xFF1E293B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: secili ? tema.vurgu : Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: tema.cerceve,
                              width: 1.4,
                            ),
                          ),
                          child: secili
                              ? const Icon(
                                  Icons.check_rounded,
                                  size: 12,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        if (liste.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 36),
            child: Center(
              child: Text('Seçili filtreye uygun kayıt bulunamadı.'),
            ),
          )
        else
          ...liste.map((kayit) {
            final isGelir = kayit.tip == IslemTipi.gelir;
            final tema = ButceController.kategoriTemasiGetir(kayit.kategori);
            return Card(
              color: Colors.white,
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFFE2E5EC)),
              ),
              child: ListTile(
                onTap: () => _kayitDetayDialog(kayit),
                leading: CircleAvatar(
                  backgroundColor: tema.arkaPlan,
                  child: Icon(
                    tema.ikon,
                    color: tema.vurgu,
                    size: 20,
                  ),
                ),
                title: Text(
                  kayit.baslik,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Row(
                  children: [
                    Icon(tema.ikon, size: 13, color: tema.vurgu),
                    const SizedBox(width: 4),
                    Text(
                      '${kayit.kategori} • ${_tarihFormatla(kayit.tarih)}',
                    ),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${isGelir ? '+' : '-'}${kayit.tutar.toStringAsFixed(2)} ₺',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color:
                            isGelir ? Colors.green.shade700 : Colors.redAccent,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Düzenle',
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      onPressed: () => _islemFormuAc(mevcutKayit: kayit),
                    ),
                    IconButton(
                      tooltip: 'Sil',
                      icon: const Icon(
                        Icons.delete_outline,
                        size: 20,
                        color: Colors.redAccent,
                      ),
                      onPressed: () {
                        _ctrl.kayitSil(kayit.id);
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              behavior: SnackBarBehavior.floating,
                              content: Text('"${kayit.baslik}" silindi.'),
                            ),
                          );
                      },
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _birikimSekmesi() {
    final oran = _ctrl.birikimOrani.clamp(0.0, 1.0);
    final yuzde = (_ctrl.birikimOrani * 100).toStringAsFixed(0);
    final kalanHedef =
        (_ctrl.birikimHedefi - _ctrl.toplamBirikim).clamp(0.0, double.infinity);
    final hareketler = _ctrl.birikimHareketleri;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 92),
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF112D46),
                Color(0xFF1696B4),
              ],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.savings_rounded,
                      size: 36,
                      color: Colors.amberAccent,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _birikimHedefiDialogAc,
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    icon: const Icon(Icons.flag_outlined, size: 18),
                    label: const Text('Hedef Düzenle'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'Kumbaradaki Birikim',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                '${_ctrl.toplamBirikim.toStringAsFixed(2)} ₺',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Hedef: ${_ctrl.birikimHedefi.toStringAsFixed(0)} ₺ (%$yuzde) • Kalan: ${kalanHedef.toStringAsFixed(0)} ₺',
                style: const TextStyle(color: Colors.white, fontSize: 12.5),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: oran,
                  minHeight: 11,
                  backgroundColor: Colors.white24,
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(Colors.amberAccent),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _kumbaraEkleDialogAc,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF112D46),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  icon: const Icon(Icons.add_circle_rounded),
                  label: const Text(
                    'Kumbaraya Tutar Ekle',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Kumbara Geçmişi',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Color(0xFF112D46),
          ),
        ),
        const SizedBox(height: 10),
        if (hareketler.isEmpty)
          const Card(
            color: Colors.white,
            elevation: 0,
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'Henüz kumbara kaydı yok. İlk birikimini eklemek için yukarıdaki butona dokun.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          )
        else
          ...hareketler.map((b) {
            return Card(
              color: Colors.white,
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFFE2E5EC)),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.amber.withValues(alpha: 0.18),
                  child: const Icon(
                    Icons.savings_rounded,
                    color: Color(0xFFB45309),
                  ),
                ),
                title: Text(
                  b.baslik,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(_tarihFormatla(b.tarih)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '+${b.tutar.toStringAsFixed(0)} ₺',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Colors.green.shade700,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Sil',
                      icon: const Icon(Icons.delete_outline, size: 20),
                      onPressed: () => _ctrl.birikimHareketiSil(b.id),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _ctrl,
      builder: (context, _) {
        Widget aktifGovde;
        if (_seciliSekme == 0) {
          aktifGovde = _genelBakisSekmesi();
        } else if (_seciliSekme == 1) {
          aktifGovde = _islemlerSekmesi();
        } else {
          aktifGovde = _birikimSekmesi();
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF5F6F8),
          appBar: AppBar(
            backgroundColor: const Color(0xFF112D46),
            foregroundColor: Colors.white,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Harcama & Bütçe Paneli',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Kullanıcı: ${widget.kullaniciAdi}',
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Ekstra Bütçe Ekle',
                icon: const Icon(Icons.add_card_outlined),
                onPressed: _ekstraButceDialogAc,
              ),
              IconButton(
                tooltip: 'Bütçe Limitini Düzenle',
                icon: const Icon(Icons.tune),
                onPressed: _butceLimitiAyarlaDialog,
              ),
              IconButton(
                tooltip: 'Çıkış Yap',
                icon: const Icon(Icons.logout),
                onPressed: _cikisYap,
              ),
            ],
          ),
          floatingActionButton: _seciliSekme == 2
              ? FloatingActionButton.extended(
                  backgroundColor: const Color(0xFF112D46),
                  foregroundColor: Colors.white,
                  onPressed: _kumbaraEkleDialogAc,
                  icon: const Icon(Icons.savings_rounded),
                  label: const Text('Kumbara Ekle'),
                )
              : FloatingActionButton.extended(
                  backgroundColor: const Color(0xFF112D46),
                  foregroundColor: Colors.white,
                  onPressed: () => _islemFormuAc(),
                  icon: const Icon(Icons.add),
                  label: const Text('İşlem Ekle'),
                ),
          body: aktifGovde,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _seciliSekme,
            onDestinationSelected: (idx) => setState(() => _seciliSekme = idx),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.pie_chart_outline),
                selectedIcon: Icon(Icons.pie_chart),
                label: 'Genel Bakış',
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long),
                label: 'İşlemler',
              ),
              NavigationDestination(
                icon: Icon(Icons.savings_outlined),
                selectedIcon: Icon(Icons.savings_rounded),
                label: 'Birikim',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BakiyeKutusu extends StatelessWidget {
  final String baslik;
  final String deger;
  final Color renk;

  const _BakiyeKutusu({
    required this.baslik,
    required this.deger,
    required this.renk,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            baslik,
            style: const TextStyle(color: Colors.white70, fontSize: 10.5),
          ),
          const SizedBox(height: 2),
          Text(
            deger,
            style: TextStyle(
              color: renk,
              fontWeight: FontWeight.bold,
              fontSize: 13.5,
            ),
          ),
        ],
      ),
    );
  }
}