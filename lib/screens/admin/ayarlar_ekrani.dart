import 'package:flutter/material.dart';
import '../../models/ayarlar.dart';
import '../../services/firebase_service.dart';

class AyarlarEkrani extends StatefulWidget {
  const AyarlarEkrani({super.key});

  @override
  State<AyarlarEkrani> createState() => _AyarlarEkraniState();
}

class _AyarlarEkraniState extends State<AyarlarEkrani> {
  final FirebaseService _service = FirebaseService();
  bool _yukleniyor = true;
  bool _kaydediliyor = false;

  final _kapanisSaatiController = TextEditingController();
  final _sktUyariController = TextEditingController();
  final _tahminGunController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ayarlariYukle();
  }

  @override
  void dispose() {
    _kapanisSaatiController.dispose();
    _sktUyariController.dispose();
    _tahminGunController.dispose();
    super.dispose();
  }

  Future<void> _ayarlariYukle() async {
    setState(() => _yukleniyor = true);
    final ayarlar = await _service.ayarlariGetir();
    setState(() {
      _kapanisSaatiController.text = ayarlar.gunKapanisSaati;
      _sktUyariController.text = ayarlar.sktUyariEsigi.toString();
      _tahminGunController.text = ayarlar.siparisTahminGunSayisi.toString();
      _yukleniyor = false;
    });
  }

  Future<void> _kaydet() async {
    setState(() => _kaydediliyor = true);
    final ayarlar = Ayarlar(
      gunKapanisSaati: _kapanisSaatiController.text.trim(),
      sktUyariEsigi: int.tryParse(_sktUyariController.text.trim()) ?? 2,
      siparisTahminGunSayisi:
          int.tryParse(_tahminGunController.text.trim()) ?? 7,
    );
    await _service.ayarlariGuncelle(ayarlar.toMap());
    setState(() => _kaydediliyor = false);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Ayarlar kaydedildi'),
        backgroundColor: Color(0xFF6C63FF),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: _yukleniyor
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ayarlar',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 32),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A3E),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Gün Kapanış Saati',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Bu saatten sonra yeni güne geçilir (örn. 05:00)',
                        style: TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _kapanisSaatiController,
                        style: const TextStyle(color: Colors.white),
                        decoration: _inputDecoration('Kapanış Saati (SS:DD)'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A3E),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SKT Uyarı Eşiği',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'SKT dolmadan kaç gün önce uyarı verilsin',
                        style: TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _sktUyariController,
                        style: const TextStyle(color: Colors.white),
                        keyboardType: TextInputType.number,
                        decoration: _inputDecoration('Gün Sayısı'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A3E),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Varsayılan Sipariş Tahmin Günü',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Sipariş tahmininde varsayılan gün sayısı',
                        style: TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _tahminGunController,
                        style: const TextStyle(color: Colors.white),
                        keyboardType: TextInputType.number,
                        decoration: _inputDecoration('Gün Sayısı'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _kaydediliyor ? null : _kaydet,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C63FF),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _kaydediliyor
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Kaydet',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white54),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.white24),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF6C63FF)),
      ),
      filled: true,
      fillColor: const Color(0xFF1E1E2E),
    );
  }
}
