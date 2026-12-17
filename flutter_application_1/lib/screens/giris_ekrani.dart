import 'package:flutter/material.dart';
import '../state/butce_controller.dart';
import 'ana_panel_ekrani.dart';

class GirisEkrani extends StatefulWidget {
  final ButceController controller;

  const GirisEkrani({super.key, required this.controller});

  @override
  State<GirisEkrani> createState() => _GirisEkraniState();
}

class _GirisEkraniState extends State<GirisEkrani> {
  final _formKey = GlobalKey<FormState>();
  final _adSoyadController = TextEditingController();
  final _epostaController = TextEditingController(text: 'sude.ates@example.com');
  final _sifreController = TextEditingController(text: '123456');
  final _sifreTekrarController = TextEditingController();
  final _butceLimitController = TextEditingController(text: '15000');

  bool _kayitModu = false;
  bool _sifreGizli = true;
  bool _sifreTekrarGizli = true;
  String? _hataMesaji;

  @override
  void dispose() {
    _adSoyadController.dispose();
    _epostaController.dispose();
    _sifreController.dispose();
    _sifreTekrarController.dispose();
    _butceLimitController.dispose();
    super.dispose();
  }

  void _modDegistir(bool kayitModunaGec) {
    if (_kayitModu == kayitModunaGec) return;
    setState(() {
      _kayitModu = kayitModunaGec;
      _hataMesaji = null;
      _sifreTekrarController.clear();
    });
  }

  void _anaPaneleGit() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => AnaPanelEkrani(
          controller: widget.controller,
          kullaniciAdi: widget.controller.kullaniciAdi,
        ),
      ),
    );
  }

  void _formuGonder() {
    setState(() {
      _hataMesaji = null;
    });

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_kayitModu) {
      final hamLimit = _butceLimitController.text
          .trim()
          .replaceAll(' ', '')
          .replaceAll(',', '.');
      final parseLimit = double.tryParse(hamLimit);

      final hata = widget.controller.kayitOlVeGirisYap(
        adSoyad: _adSoyadController.text,
        eposta: _epostaController.text,
        sifre: _sifreController.text,
        baslangicButceLimiti: parseLimit,
      );

      if (hata != null) {
        setState(() {
          _hataMesaji = hata;
        });
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Hesabın oluşturuldu, hoş geldin ${_adSoyadController.text.trim()}!',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      _anaPaneleGit();
    } else {
      final hata = widget.controller.girisYap(
        eposta: _epostaController.text,
        sifre: _sifreController.text,
      );

      if (hata != null) {
        setState(() {
          _hataMesaji = hata;
        });
        return;
      }

      _anaPaneleGit();
    }
  }

  void _hizliDemoGiris() {
    widget.controller.girisYap(
      eposta: 'sude.ates@example.com',
      sifre: '123456',
    );
    _anaPaneleGit();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF112D46),
              Color(0xFF1696B4),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Card(
                  elevation: 10,
                  shadowColor: Colors.black26,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xFF1696B4).withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Icon(
                              Icons.account_balance_wallet_rounded,
                              size: 32,
                              color: Color(0xFF112D46),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _kayitModu ? 'Yeni Hesap Oluştur' : 'Akıllı Bütçe Takibi',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF112D46),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _kayitModu
                                ? 'Kişisel bütçe hedeflerini ve harcamalarını takip etmek için üye ol.'
                                : 'Gelir, gider ve aylık bütçe limitini tek panelden yönet.',
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: Color(0xFF5B6B7C),
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _ModSecimButonu(
                                    baslik: 'Giriş Yap',
                                    secili: !_kayitModu,
                                    onTap: () => _modDegistir(false),
                                  ),
                                ),
                                Expanded(
                                  child: _ModSecimButonu(
                                    baslik: 'Kayıt Ol',
                                    secili: _kayitModu,
                                    onTap: () => _modDegistir(true),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          if (_hataMesaji != null) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDC2626).withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFDC2626).withValues(alpha: 0.35),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline_rounded,
                                    color: Color(0xFFDC2626),
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _hataMesaji!,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: Color(0xFF991B1B),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],
                          if (_kayitModu) ...[
                            TextFormField(
                              controller: _adSoyadController,
                              textCapitalization: TextCapitalization.words,
                              decoration: InputDecoration(
                                labelText: 'Ad Soyad',
                                prefixIcon: const Icon(Icons.person_outline),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              validator: (value) {
                                if (!_kayitModu) return null;
                                if (value == null || value.trim().length < 2) {
                                  return 'Lütfen ad ve soyadını gir';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                          ],
                          TextFormField(
                            controller: _epostaController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              labelText: 'E-posta Adresi',
                              prefixIcon: const Icon(Icons.mail_outline),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'E-posta alanı boş bırakılamaz';
                              }
                              if (!value.contains('@') || !value.contains('.')) {
                                return 'Geçerli bir e-posta adresi gir';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _sifreController,
                            obscureText: _sifreGizli,
                            decoration: InputDecoration(
                              labelText: 'Şifre',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() {
                                    _sifreGizli = !_sifreGizli;
                                  });
                                },
                                icon: Icon(
                                  _sifreGizli
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Şifre alanı boş bırakılamaz';
                              }
                              if (value.length < 4) {
                                return 'Şifre en az 4 karakter olmalı';
                              }
                              return null;
                            },
                          ),
                          if (_kayitModu) ...[
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _sifreTekrarController,
                              obscureText: _sifreTekrarGizli,
                              decoration: InputDecoration(
                                labelText: 'Şifre Tekrarı',
                                prefixIcon: const Icon(Icons.lock_reset_outlined),
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    setState(() {
                                      _sifreTekrarGizli = !_sifreTekrarGizli;
                                    });
                                  },
                                  icon: Icon(
                                    _sifreTekrarGizli
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              validator: (value) {
                                if (!_kayitModu) return null;
                                if (value == null || value.isEmpty) {
                                  return 'Lütfen şifreni tekrar gir';
                                }
                                if (value != _sifreController.text) {
                                  return 'Şifreler birbiriyle eşleşmiyor';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _butceLimitController,
                              keyboardType: const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: InputDecoration(
                                labelText: 'Aylık Bütçe Hedefi (₺)',
                                prefixIcon: const Icon(Icons.savings_outlined),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              validator: (value) {
                                if (!_kayitModu) return null;
                                final ham = (value ?? '')
                                    .trim()
                                    .replaceAll(' ', '')
                                    .replaceAll(',', '.');
                                final tutar = double.tryParse(ham);
                                if (tutar == null || tutar <= 0) {
                                  return 'Geçerli bir aylık bütçe limiti gir';
                                }
                                return null;
                              },
                            ),
                          ],
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: _formuGonder,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF112D46),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              _kayitModu ? 'Hesap Oluştur ve Başla' : 'Giriş Yap',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton(
                            onPressed: _hizliDemoGiris,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF1696B4),
                              side: const BorderSide(color: Color(0xFF1696B4)),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text(
                              'Hızlı Demo Girişi',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _kayitModu
                                    ? 'Zaten hesabın var mı?'
                                    : 'Henüz hesabın yok mu?',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: Color(0xFF5B6B7C),
                                ),
                              ),
                              TextButton(
                                onPressed: () => _modDegistir(!_kayitModu),
                                child: Text(
                                  _kayitModu ? 'Giriş Yap' : 'Kayıt Ol',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF112D46),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ModSecimButonu extends StatelessWidget {
  final String baslik;
  final bool secili;
  final VoidCallback onTap;

  const _ModSecimButonu({
    required this.baslik,
    required this.secili,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: secili ? const Color(0xFF112D46) : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Text(
          baslik,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: secili ? Colors.white : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }
}