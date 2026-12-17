import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/finans_kaydi.dart';
import 'package:flutter_application_1/state/butce_controller.dart';
import 'package:flutter_application_1/widgets/butce_grafikleri.dart';
import 'package:flutter_application_1/screens/giris_ekrani.dart';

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

  /// Backend'e giden bir işlemi çalıştırır; hata olursa SnackBar gösterir.
  /// Başarılıysa true döner.
  Future<bool> _sunucuIslemi(Future<void> Function() islem) async {
    try {
      await islem();
      return true;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
        if (!_ctrl.girisYapildi) _cikisYap(); // oturum süresi dolduysa
      }
      return false;
    }
  }

  Future<void> _yenile() => _sunucuIslemi(_ctrl.yenile);

  String _tarihFormatla(DateTime d) {
    final gun = d.day.toString().padLeft(2, '0');
    final ay = d.month.toString().padLeft(2, '0');
    return '$gun.$ay.${d.year}';
  }

  Color _alarmRengiGetir(ButceAlarmSeviyesi seviye) {
    switch (seviye) {
      case ButceAlarmSeviyesi.kritik:
        return Colors.redAccent;
      case ButceAlarmSeviyesi.uyari:
        return Colors.amber.shade600;
      case ButceAlarmSeviyesi.guvenli:
        return const Color(0xFF1696B4);
    }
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
    final giderKategorileri = _ctrl.kategoriler
        .where((k) => k != 'Tümü' && k != 'Gelir / Burs')
        .toList();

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
                      DropdownButtonFormField<String>(
                        initialValue: seciliKategori,
                        decoration: const InputDecoration(
                          labelText: 'Kategori',
                          border: OutlineInputBorder(),
                        ),
                        items: giderKategorileri
                            .map(
                              (k) => DropdownMenuItem(value: k, child: Text(k)),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setModalState(() => seciliKategori = val);
                          }
                        },
                      )
                    else
                      const InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Kategori',
                          border: OutlineInputBorder(),
                        ),
                        child: Text('Gelir / Burs'),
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

                        final not = notController.text.trim();
                        Navigator.pop(ctx);
                        if (duzenlemeModu) {
                          _sunucuIslemi(() => _ctrl.kayitGuncelle(
                                mevcutKayit.copyWith(
                                  baslik: baslik,
                                  tutar: tutar,
                                  kategori: seciliKategori,
                                  tip: seciliTip,
                                  not: not,
                                ),
                              ));
                        } else {
                          _sunucuIslemi(() => _ctrl.kayitEkle(
                                baslik: baslik,
                                tutar: tutar,
                                kategori: seciliKategori,
                                tip: seciliTip,
                                not: not,
                              ));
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
      text: _ctrl.aylikButceLimiti.toStringAsFixed(0),
    );

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Aylık Bütçe Limiti'),
          content: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Limit Tutarı (₺)',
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
                final yeniLimit = double.tryParse(
                  controller.text.trim().replaceAll(',', '.'),
                );
                if (yeniLimit != null && yeniLimit > 0) {
                  Navigator.pop(ctx);
                  _sunucuIslemi(() => _ctrl.butceLimitiGuncelle(yeniLimit));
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
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(kayit.baslik),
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
                Navigator.pop(ctx);
                _sunucuIslemi(() => _ctrl.kayitSil(kayit.id));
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
    _ctrl.cikisYap();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => GirisEkrani(controller: _ctrl),
      ),
    );
  }

  Widget _ozetKartOlustur() {
    final barDegeri = _ctrl.butceKullanimOrani.clamp(0.0, 1.0);
    final alarmRenk = _alarmRengiGetir(_ctrl.alarmSeviyesi);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF112D46),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Net Bakiye',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              Text(
                '${_ctrl.tumKayitlar.length} işlem',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 4),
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
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Bütçe Limiti: ${_ctrl.aylikButceLimiti.toStringAsFixed(0)} ₺',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
              InkWell(
                onTap: _butceLimitiAyarlaDialog,
                child: const Text(
                  'Limiti Düzenle',
                  style: TextStyle(
                    color: Colors.lightBlueAccent,
                    fontSize: 12,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: barDegeri,
              minHeight: 10,
              backgroundColor: Colors.white24,
              valueColor: AlwaysStoppedAnimation<Color>(alarmRenk),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _ctrl.alarmMesaji,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _genelBakisSekmesi() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 92),
      children: [
        _ozetKartOlustur(),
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
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _ctrl.kategoriler.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final kat = _ctrl.kategoriler[index];
              final secili = kat == _ctrl.seciliKategori;
              return ChoiceChip(
                label: Text(kat),
                selected: secili,
                onSelected: (_) => _ctrl.kategoriSec(kat),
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
                  backgroundColor: isGelir
                      ? Colors.green.withValues(alpha: 0.14)
                      : Colors.red.withValues(alpha: 0.14),
                  child: Icon(
                    isGelir ? Icons.arrow_downward : Icons.arrow_upward,
                    color: isGelir ? Colors.green.shade700 : Colors.redAccent,
                  ),
                ),
                title: Text(
                  kayit.baslik,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${kayit.kategori} • ${_tarihFormatla(kayit.tarih)}',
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
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: const Color(0xFF112D46),
            foregroundColor: Colors.white,
            onPressed: () => _islemFormuAc(),
            icon: const Icon(Icons.add),
            label: const Text('İşlem Ekle'),
          ),
          body: _ctrl.yukleniyor && _ctrl.tumKayitlar.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _yenile,
                  child: _seciliSekme == 0
                      ? _genelBakisSekmesi()
                      : _islemlerSekmesi(),
                ),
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            baslik,
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
          const SizedBox(height: 2),
          Text(
            deger,
            style: TextStyle(
              color: renk,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}