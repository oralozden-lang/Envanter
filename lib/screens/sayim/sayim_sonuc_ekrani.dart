import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/sube.dart';
import '../../services/firebase_service.dart';

const _anaRenk = Color(0xFF2196F3);
const _arkaplan = Color(0xFFE8F4FD);
const _kartRenk = Colors.white;
const _yaziRenk = Color(0xFF1A1A2E);
const _yaziAcik = Color(0xFF666666);

class SayimSonucEkrani extends StatefulWidget {
  final Sube sube;
  final String tarih;
  final bool gunKapali;

  const SayimSonucEkrani({
    super.key,
    required this.sube,
    required this.tarih,
    this.gunKapali = false,
  });

  @override
  State<SayimSonucEkrani> createState() => _SayimSonucEkraniState();
}

class _SayimSonucEkraniState extends State<SayimSonucEkrani> {
  final FirebaseService _service = FirebaseService();
  bool _yukleniyor = true;
  bool _siraliyorMu = false;
  bool _kaydedildi = false;
  bool _gunKapatiliyor = false;
  late bool _gunKapali;

  List<Map<String, dynamic>> _urunler = [];

  @override
  void initState() {
    super.initState();
    _gunKapali = widget.gunKapali;
    _verileriYukle();
  }

  Future<void> _verileriYukle() async {
    setState(() => _yukleniyor = true);

    final bolumler = await _service.bolumleriGetir(widget.sube.id);
    final Map<String, Map<String, dynamic>> toplananUrunler = {};

    for (final bolum in bolumler) {
      final kayitlar = await _service.sayimKayitlariniGetir(
        widget.sube.id,
        widget.tarih,
        bolum.id,
      );

      for (final kayit in kayitlar) {
        final urunAd = kayit['urunAd'] ?? '';
        if (urunAd.isEmpty) continue;

        final kayitId = kayit['kayitId'] ?? '';
        final bolumId = kayit['bolumId'] ?? '';
        final toplam = (kayit['toplam'] ?? 0).toDouble();
        final sayimTipi = kayit['sayimTipi'] ?? 'tarti';
        final birim = sayimTipi == 'koli' ? 'adet' : 'kg';

        if (toplananUrunler.containsKey(urunAd)) {
          toplananUrunler[urunAd]!['toplam'] += toplam;
          // En son kayıt id'sini tut (düzenleme için)
          toplananUrunler[urunAd]!['kayitId'] = kayitId;
          toplananUrunler[urunAd]!['bolumId'] = bolumId;
          toplananUrunler[urunAd]!['sayimTipi'] = sayimTipi;
        } else {
          toplananUrunler[urunAd] = {
            'urunAd': urunAd,
            'toplam': toplam,
            'birim': birim,
            'kayitId': kayitId,
            'bolumId': bolumId,
            'sayimTipi': sayimTipi,
          };
        }
      }
    }

    final kayitliSira = await _service.urunSirasiGetir(widget.sube.id);
    List<Map<String, dynamic>> sirali = [];

    if (kayitliSira.isNotEmpty) {
      for (final urunAd in kayitliSira) {
        if (toplananUrunler.containsKey(urunAd)) {
          sirali.add(toplananUrunler[urunAd]!);
          toplananUrunler.remove(urunAd);
        }
      }
      final kalanlar = toplananUrunler.values.toList()
        ..sort(
          (a, b) => (a['urunAd'] as String).compareTo(b['urunAd'] as String),
        );
      sirali.addAll(kalanlar);
    } else {
      sirali = toplananUrunler.values.toList()
        ..sort(
          (a, b) => (a['urunAd'] as String).compareTo(b['urunAd'] as String),
        );
    }

    setState(() {
      _urunler = sirali;
      _yukleniyor = false;
    });
  }

  Future<void> _sirasiKaydet() async {
    final sira = _urunler.map((u) => u['urunAd'] as String).toList();
    await _service.urunSirasiKaydet(widget.sube.id, sira);
    setState(() {
      _siraliyorMu = false;
      _kaydedildi = true;
    });
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _kaydedildi = false);
  }

  Future<void> _gunuKapat() async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A3E),
        title: const Text('Günü Kapat', style: TextStyle(color: Colors.white)),
        content: Text(
          '${widget.tarih} tarihli sayımı kapatmak istediğinize emin misiniz?\n\nKapatıldıktan sonra düzenleme için yönetici onayı gerekir.',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('İptal', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text('Günü Kapat'),
          ),
        ],
      ),
    );

    if (onay == true) {
      setState(() => _gunKapatiliyor = true);
      await _service.gunuKapat(widget.sube.id, widget.tarih);
      if (!mounted) return;
      Navigator.pop(context, true);
    }
  }

  Future<void> _duzenlemeAc() async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A3E),
        title: const Text(
          'Düzenlemeyi Aç',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Bu günün sayımını düzenlemek istediğinize emin misiniz?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('İptal', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text('Düzenlemeyi Aç'),
          ),
        ],
      ),
    );
    if (onay == true) {
      await _service.duzenlemeAc(widget.sube.id, widget.tarih);
      setState(() => _gunKapali = false);
    }
  }

  void _miktarDuzenleDialog(Map<String, dynamic> urun) {
    final controller = TextEditingController(
      text: (urun['toplam'] as double).toStringAsFixed(
        urun['birim'] == 'adet' ? 0 : 3,
      ),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A3E),
        title: Text(
          urun['urunAd'] as String,
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
          ],
          style: const TextStyle(color: Colors.white, fontSize: 18),
          decoration: InputDecoration(
            labelText: 'Miktar (${urun['birim']})',
            labelStyle: const TextStyle(color: Colors.white54),
            suffixText: urun['birim'] as String,
            suffixStyle: const TextStyle(color: Colors.white54),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.white24),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: _anaRenk),
            ),
            filled: true,
            fillColor: const Color(0xFF1E1E2E),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () async {
              final yeniMiktar = double.tryParse(controller.text.trim());
              if (yeniMiktar == null) return;
              Navigator.pop(context);
              await _miktarGuncelle(urun, yeniMiktar);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _anaRenk,
              foregroundColor: Colors.white,
            ),
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }

  Future<void> _miktarGuncelle(
    Map<String, dynamic> urun,
    double yeniMiktar,
  ) async {
    final kayitId = urun['kayitId'] as String;
    final bolumId = urun['bolumId'] as String;

    // Firestore'da toplam alanını güncelle
    await _service.sayimKayitGuncelle(
      subeId: widget.sube.id,
      tarih: widget.tarih,
      bolumId: bolumId,
      kayitId: kayitId,
      yeniToplam: yeniMiktar,
    );

    // Lokal listeyi güncelle
    setState(() {
      final idx = _urunler.indexWhere((u) => u['urunAd'] == urun['urunAd']);
      if (idx >= 0) {
        _urunler[idx] = {..._urunler[idx], 'toplam': yeniMiktar};
      }
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${urun['urunAd']} güncellendi'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  double get _genelToplamKg => _urunler
      .where((u) => u['birim'] == 'kg')
      .fold(0.0, (sum, u) => sum + (u['toplam'] as double));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _arkaplan,
      appBar: AppBar(
        backgroundColor: _anaRenk,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.sube.ad,
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
            Text(
              widget.tarih,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
        actions: [
          if (_gunKapali)
            TextButton.icon(
              onPressed: _duzenlemeAc,
              icon: const Icon(Icons.lock_open, color: Colors.white),
              label: const Text(
                'Düzenlemeyi Aç',
                style: TextStyle(color: Colors.white),
              ),
            )
          else if (_kaydedildi)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Icon(Icons.check_circle, color: Colors.greenAccent),
            )
          else if (_siraliyorMu)
            TextButton.icon(
              onPressed: _sirasiKaydet,
              icon: const Icon(Icons.save, color: Colors.white),
              label: const Text(
                'Kaydet',
                style: TextStyle(color: Colors.white),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.sort, color: Colors.white),
              tooltip: 'Sıralamayı Düzenle',
              onPressed: () => setState(() => _siraliyorMu = true),
            ),
        ],
      ),
      body: _yukleniyor
          ? const Center(child: CircularProgressIndicator(color: _anaRenk))
          : _urunler.isEmpty
          ? const Center(
              child: Text(
                'Bu gün için sayım kaydı bulunamadı.',
                style: TextStyle(color: _yaziAcik),
              ),
            )
          : Column(
              children: [
                // Durum bandı
                if (_gunKapali)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    color: Colors.orange.shade100,
                    child: const Row(
                      children: [
                        Icon(Icons.lock, color: Colors.orange, size: 16),
                        SizedBox(width: 8),
                        Text(
                          'Gün kapatılmış — salt okunur',
                          style: TextStyle(color: Colors.orange),
                        ),
                      ],
                    ),
                  ),

                // Özet
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _kartRenk,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      _ozetItem(
                        Icons.inventory_2,
                        '${_urunler.length}',
                        'Ürün',
                        Colors.purple,
                      ),
                      const VerticalDivider(width: 32),
                      _ozetItem(
                        Icons.scale,
                        '${_genelToplamKg.toStringAsFixed(3)} kg',
                        'Genel Toplam',
                        Colors.green,
                      ),
                    ],
                  ),
                ),

                if (_siraliyorMu)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    color: Colors.orange.shade50,
                    child: const Row(
                      children: [
                        Icon(Icons.drag_handle, color: Colors.orange, size: 16),
                        SizedBox(width: 8),
                        Text(
                          'Sürükleyerek sıralayın, sonra Kaydet\'e basın',
                          style: TextStyle(color: Colors.orange, fontSize: 13),
                        ),
                      ],
                    ),
                  ),

                if (!_gunKapali && !_siraliyorMu)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                    child: Row(
                      children: const [
                        Icon(Icons.touch_app, color: _yaziAcik, size: 14),
                        SizedBox(width: 4),
                        Text(
                          'Ürüne tıklayarak miktarı düzenleyebilirsiniz',
                          style: TextStyle(color: _yaziAcik, fontSize: 12),
                        ),
                      ],
                    ),
                  ),

                // Liste başlığı
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                  child: Row(
                    children: const [
                      Expanded(
                        child: Text(
                          'ÜRÜN',
                          style: TextStyle(
                            color: _yaziAcik,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      Text(
                        'TOPLAM',
                        style: TextStyle(
                          color: _yaziAcik,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),

                // Ürün listesi
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                    decoration: BoxDecoration(
                      color: _kartRenk,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: _siraliyorMu
                          ? ReorderableListView.builder(
                              itemCount: _urunler.length,
                              onReorder: (eskiIndex, yeniIndex) {
                                setState(() {
                                  if (yeniIndex > eskiIndex) yeniIndex--;
                                  final item = _urunler.removeAt(eskiIndex);
                                  _urunler.insert(yeniIndex, item);
                                });
                              },
                              itemBuilder: (context, index) => _urunSatiri(
                                index,
                                _urunler[index],
                                siralama: true,
                              ),
                            )
                          : ListView.separated(
                              padding: EdgeInsets.zero,
                              itemCount: _urunler.length,
                              separatorBuilder: (_, __) => const Divider(
                                height: 1,
                                indent: 16,
                                endIndent: 16,
                              ),
                              itemBuilder: (context, index) =>
                                  _urunSatiri(index, _urunler[index]),
                            ),
                    ),
                  ),
                ),

                // Günü Kapat butonu (sadece açık günde)
                if (!_gunKapali)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: _gunKapatiliyor ? null : _gunuKapat,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: _gunKapatiliyor
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.lock_outline),
                        label: Text(
                          _gunKapatiliyor ? 'Kapatılıyor...' : 'Günü Kapat',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  const SizedBox(height: 16),
              ],
            ),
    );
  }

  Widget _urunSatiri(
    int index,
    Map<String, dynamic> urun, {
    bool siralama = false,
  }) {
    final toplam = urun['toplam'] as double;
    final birim = urun['birim'] as String;
    final dokunulabilir = !_gunKapali && !siralama;

    return InkWell(
      key: ValueKey(urun['urunAd']),
      onTap: dokunulabilir ? () => _miktarDuzenleDialog(urun) : null,
      child: Container(
        color: _kartRenk,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            if (siralama)
              const Padding(
                padding: EdgeInsets.only(right: 8),
                child: Icon(Icons.drag_handle, color: Colors.grey, size: 20),
              )
            else
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _anaRenk.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    color: _anaRenk,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                urun['urunAd'] as String,
                style: const TextStyle(
                  color: _yaziRenk,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (dokunulabilir)
              const Icon(Icons.edit, color: Colors.grey, size: 14),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: toplam > 0
                    ? _anaRenk.withValues(alpha: 0.1)
                    : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: toplam > 0
                      ? _anaRenk.withValues(alpha: 0.3)
                      : Colors.grey.shade300,
                ),
              ),
              child: Text(
                toplam > 0
                    ? '${toplam.toStringAsFixed(birim == 'adet' ? 0 : 3)} $birim'
                    : '—',
                style: TextStyle(
                  color: toplam > 0 ? _anaRenk : Colors.grey,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ozetItem(IconData ikon, String deger, String baslik, Color renk) {
    return Expanded(
      child: Row(
        children: [
          Icon(ikon, color: renk, size: 28),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                deger,
                style: TextStyle(
                  color: renk,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                baslik,
                style: const TextStyle(color: _yaziAcik, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
