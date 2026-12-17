import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/giris_ekrani.dart';
import 'package:flutter_application_1/state/butce_controller.dart';

void main() {
  runApp(const AkilliButceUygulamasi());
}

class AkilliButceUygulamasi extends StatefulWidget {
  const AkilliButceUygulamasi({super.key});

  @override
  State<AkilliButceUygulamasi> createState() => _AkilliButceUygulamasiState();
}

class _AkilliButceUygulamasiState extends State<AkilliButceUygulamasi> {
  final ButceController _butceController = ButceController();

  @override
  void dispose() {
    _butceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Akıllı Harcama ve Bütçe Takip',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF112D46),
          primary: const Color(0xFF112D46),
          secondary: const Color(0xFF1696B4),
        ),
        useMaterial3: true,
      ),
      home: GirisEkrani(controller: _butceController),
    );
  }
}