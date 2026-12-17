import 'package:flutter/material.dart';
import 'package:flutter_application_1/state/butce_controller.dart';
import 'package:flutter_application_1/screens/ana_panel_ekrani.dart';

class GirisEkrani extends StatefulWidget {
  final ButceController controller;

  const GirisEkrani({
    super.key,
    required this.controller,
  });

  @override
  State<GirisEkrani> createState() => _GirisEkraniState();
}

class _GirisEkraniState extends State<GirisEkrani> {
  final _formKey = GlobalKey<FormState>();
  final _kullaniciController = TextEditingController(text: 'sude.ates');
  final _sifreController = TextEditingController(text: '123456');

  bool _sifreGizli = true;
  bool _oturumAcikTut = true;
  bool _yukleniyor = false;

  @override
  void dispose() {
    _kullaniciController.dispose();
    _sifreController.dispose();
    super.dispose();
  }

  Future<void> _girisYap({String? demoKullanici}) async {
    if (demoKullanici == null && !(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _yukleniyor = true);
    try {
      // Backend'e giriş isteği (demo için /api/auth/demo, normalde /api/auth/giris)
      if (demoKullanici != null) {
        await widget.controller.demoGiris();
      } else {
        await widget.controller.girisYap(
          _kullaniciController.text.trim(),
          _sifreController.text,
          oturumAcikTut: _oturumAcikTut,
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _yukleniyor = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
      return;
    }
    if (!mounted) return;
    setState(() => _yukleniyor = false);

    final aktifKullanici = demoKullanici ?? _kullaniciController.text.trim();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => AnaPanelEkrani(
          controller: widget.controller,
          kullaniciAdi: aktifKullanici,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8E8ED),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              color: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
                side: const BorderSide(color: Color(0xFFDCDFE6)),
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
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: const Color(0xFF112D46),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Column(
                          children: [
                            Icon(
                              Icons.account_balance_wallet_outlined,
                              color: Colors.white,
                              size: 38,
                            ),
                            SizedBox(height: 10),
                            Text(
                              'Akıllı Harcama & Bütçe',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Bireysel gelir, gider ve bütçe alarm yönetimi',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _kullaniciController,
                        decoration: const InputDecoration(
                          labelText: 'Kullanıcı Adı veya E-posta',
                          prefixIcon: Icon(Icons.person_outline),
                          border: OutlineInputBorder(),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Lütfen kullanıcı adı gir.';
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
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _sifreGizli
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                            ),
                            onPressed: () {
                              setState(() => _sifreGizli = !_sifreGizli);
                            },
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.length < 4) {
                            return 'Şifre en az 4 karakter olmalı.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Checkbox(
                            value: _oturumAcikTut,
                            onChanged: (val) {
                              setState(() => _oturumAcikTut = val ?? true);
                            },
                          ),
                          const Text('Oturumu açık tut'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF112D46),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _yukleniyor ? null : () => _girisYap(),
                        child: _yukleniyor
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Giriş Yap',
                                style: TextStyle(fontSize: 15),
                              ),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _yukleniyor
                            ? null
                            : () => _girisYap(demoKullanici: 'Demo Hesap'),
                        icon: const Icon(Icons.bolt_outlined),
                        label: const Text('Hızlı Demo Girişi'),
                      ),
                    ],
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