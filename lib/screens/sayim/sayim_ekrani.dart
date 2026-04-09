import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/bolum.dart';
import '../../models/sube.dart';
import '../../models/urun.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_service.dart';

const _anaRenk = Color(0xFF2196F3);
const _arkaplan = Color(0xFFE8F4FD);
const _kartRenk = Colors.white;
const _yaziRenk = Color(0xFF1A1A2E);
const _yaziAcik = Color(0xFF666666);

class SayimEkrani extends StatefulWidget {
  final Sube sube;
  final Bolum bolum;
  final String tarih;

  const SayimEkrani({
    super.key,
    required this.sube,
    required this.bolum,
    required this.tarih,
  });

  @override
  State<SayimEkrani> createState() => _SayimEkraniState();
}

class _SayimEkraniState extends State<SayimEkrani> {
  final FirebaseService _service = FirebaseService();
  final Map<String, TextEditingController> _miktarControllers = {};
  final Map<String, TextEditingController> _ekstraControllers = {};
  final List<FocusNode> _focusNodes = [];
  late List<BolumUrunu> _urunler;
  List<Urun> _tumUrunler = [];
  bool _kaydediliyor = false;
  bool _kaydedildi = false;

  @override
  void initState() {
    super.initState();
    _urunler = List.from(widget.bolum.urunler);
    _controllersOlustur();
    _verileriYukle();
  }

  void _controllersOlustur() {
    for (final c in _miktarControllers.values) c.dispose();
    for (final c in _ekstraControllers.values) c.dispose();
    for (final f in _focusNodes) f.dispose();
    _miktarControllers.clear();
    _ekstraControllers.clear();
    _focusNodes.clear();

    for (int i = 0; i < _urunler.length; i++) {
      final urun = _urunler[i];
      _miktarControllers[urun.kayitId] = TextEditingController();
      _ekstraControllers[urun.kayitId] = TextEditingController();
      _focusNodes.add(FocusNode());
    }
  }

  Future<void> _verileriYukle() async {
    final tumUrunler = await _service.urunleriGetir();
    final kayitlar = await _service.sayimKayitlariniGetir(
      widget.sube.id,
      widget.tarih,
      widget.bolum.id,
    );
    for (final kayit in kayitlar) {
      final kayitId = kayit['kayitId'] ?? '';
      if (_miktarControllers.containsKey(kayitId)) {
        _miktarControllers[kayitId]!.text = kayit['miktar'] == 0
            ? ''
            : kayit['miktar'].toString();
        _ekstraControllers[kayitId]!.text = kayit['ekstraMiktar'] == 0
            ? ''
            : kayit['ekstraMiktar'].toString();
      }
    }
    setState(() {
      _tumUrunler = tumUrunler.where((u) => u.aktif).toList()
        ..sort((a, b) => a.ad.compareTo(b.ad));
    });
  }

  Future<void> _otomatikKaydet(BolumUrunu urun) async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final miktar =
        double.tryParse(
          _miktarControllers[urun.kayitId]?.text.replaceAll(',', '.') ?? '',
        ) ??
        0;
    final ekstra =
        double.tryParse(
          _ekstraControllers[urun.kayitId]?.text.replaceAll(',', '.') ?? '',
        ) ??
        0;
    final toplam = urun.toplamHesapla(miktar, ekstra);

    await _service.sayimKaydet(
      subeId: widget.sube.id,
      tarih: widget.tarih,
      bolumId: widget.bolum.id,
      bolumAd: widget.bolum.ad,
      kayitId: urun.kayitId,
      urunId: urun.urunId,
      urunAd: urun.urunAd,
      sayimTipi: urun.sayimTipi,
      dara: urun.dara,
      paketAgirlik: urun.paketAgirlik,
      kutuIciAdet: urun.kutuIciAdet,
      miktar: miktar,
      ekstraMiktar: ekstra,
      toplam: toplam,
      kullaniciId: authService.aktifKullanici?.id ?? '',
    );
  }

  Future<void> _tumunuKaydet() async {
    setState(() {
      _kaydediliyor = true;
      _kaydedildi = false;
    });
    for (final urun in _urunler) {
      await _otomatikKaydet(urun);
    }
    setState(() {
      _kaydediliyor = false;
      _kaydedildi = true;
    });
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _kaydedildi = false);
  }

  Future<void> _bolumUrunleriniGuncelle() async {
    for (int i = 0; i < _urunler.length; i++) {
      _urunler[i].siraNo = i;
    }
    await _service.bolumGuncelle(widget.sube.id, widget.bolum.id, {
      'urunler': _urunler.map((u) => u.toMap()).toList(),
    });
  }

  void _urunEkleDialog() {
    Urun? secilenUrun;
    String sayimTipi = 'tarti';
    final daraController = TextEditingController();
    final paketAgirlikController = TextEditingController();
    final kutuIciAdetController = TextEditingController();
    String aramaMetni = '';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          final filtrelenmis = _tumUrunler
              .where(
                (u) => u.ad.toLowerCase().contains(aramaMetni.toLowerCase()),
              )
              .toList();

          return AlertDialog(
            title: const Text('Ürün Ekle'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    onChanged: (val) => setDialogState(() => aramaMetni = val),
                    decoration: const InputDecoration(
                      labelText: 'Ürün Ara',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    constraints: const BoxConstraints(maxHeight: 150),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: filtrelenmis.map((urun) {
                          final secili = secilenUrun?.id == urun.id;
                          return ListTile(
                            dense: true,
                            title: Text(
                              urun.ad,
                              style: TextStyle(
                                color: secili ? _anaRenk : _yaziRenk,
                                fontWeight: secili
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                            selected: secili,
                            selectedTileColor: _anaRenk.withValues(alpha: 0.1),
                            onTap: () =>
                                setDialogState(() => secilenUrun = urun),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Sayım Tipi',
                    style: TextStyle(color: _yaziAcik, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Column(
                    children: [
                      _sayimTipiButon(
                        'tarti',
                        sayimTipi,
                        '⚖️ Tartı ile say',
                        'Dara düşülür',
                        () => setDialogState(() => sayimTipi = 'tarti'),
                      ),
                      const SizedBox(height: 6),
                      _sayimTipiButon(
                        'paket',
                        sayimTipi,
                        '📦 Paket say',
                        'Her paket kaç kg?',
                        () => setDialogState(() => sayimTipi = 'paket'),
                      ),
                      const SizedBox(height: 6),
                      _sayimTipiButon(
                        'koli',
                        sayimTipi,
                        '🗃️ Koli say',
                        'Her kolide kaç adet?',
                        () => setDialogState(() => sayimTipi = 'koli'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (sayimTipi == 'tarti')
                    TextField(
                      controller: daraController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Dara (kg)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  if (sayimTipi == 'paket')
                    TextField(
                      controller: paketAgirlikController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Paket Ağırlığı (kg)',
                        hintText: 'örn: 0.5',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  if (sayimTipi == 'koli')
                    TextField(
                      controller: kutuIciAdetController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Koli İçi Adet',
                        hintText: 'örn: 12',
                        border: OutlineInputBorder(),
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('İptal'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (secilenUrun == null) return;
                  final yeniUrun = BolumUrunu.yeni(
                    urunId: secilenUrun!.id,
                    urunAd: secilenUrun!.ad,
                    sayimTipi: sayimTipi,
                    dara:
                        double.tryParse(
                          daraController.text.replaceAll(',', '.'),
                        ) ??
                        0,
                    paketAgirlik:
                        double.tryParse(
                          paketAgirlikController.text.replaceAll(',', '.'),
                        ) ??
                        0,
                    kutuIciAdet:
                        double.tryParse(kutuIciAdetController.text) ?? 1,
                    siraNo: _urunler.length,
                  );
                  _urunler.add(yeniUrun);
                  _controllersOlustur();
                  await _bolumUrunleriniGuncelle();
                  await _verileriYukle();
                  if (!mounted) return;
                  Navigator.pop(context);
                  setState(() {});
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _anaRenk,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Ekle'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _sayimTipiButon(
    String tip,
    String secilenTip,
    String baslik,
    String aciklama,
    VoidCallback onTap,
  ) {
    final secili = tip == secilenTip;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: secili ? _anaRenk.withValues(alpha: 0.1) : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: secili ? _anaRenk : Colors.grey.shade300,
            width: secili ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(
              baslik,
              style: TextStyle(
                color: secili ? _anaRenk : _yaziRenk,
                fontWeight: secili ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            const Spacer(),
            Text(
              aciklama,
              style: const TextStyle(color: _yaziAcik, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  void _urunDuzenleDialog(int index) {
    final urun = _urunler[index];
    String sayimTipi = urun.sayimTipi;
    final daraController = TextEditingController(
      text: urun.dara == 0 ? '' : urun.dara.toString(),
    );
    final paketAgirlikController = TextEditingController(
      text: urun.paketAgirlik == 0 ? '' : urun.paketAgirlik.toString(),
    );
    final kutuIciAdetController = TextEditingController(
      text: urun.kutuIciAdet == 1 ? '' : urun.kutuIciAdet.toInt().toString(),
    );

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(urun.urunAd),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Sayım Tipi',
                  style: TextStyle(color: _yaziAcik, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Column(
                  children: [
                    _sayimTipiButon(
                      'tarti',
                      sayimTipi,
                      '⚖️ Tartı ile say',
                      'Dara düşülür',
                      () => setDialogState(() => sayimTipi = 'tarti'),
                    ),
                    const SizedBox(height: 6),
                    _sayimTipiButon(
                      'paket',
                      sayimTipi,
                      '📦 Paket say',
                      'Her paket kaç kg?',
                      () => setDialogState(() => sayimTipi = 'paket'),
                    ),
                    const SizedBox(height: 6),
                    _sayimTipiButon(
                      'koli',
                      sayimTipi,
                      '🗃️ Koli say',
                      'Her kolide kaç adet?',
                      () => setDialogState(() => sayimTipi = 'koli'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (sayimTipi == 'tarti')
                  TextField(
                    controller: daraController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Dara (kg)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                if (sayimTipi == 'paket')
                  TextField(
                    controller: paketAgirlikController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Paket Ağırlığı (kg)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                if (sayimTipi == 'koli')
                  TextField(
                    controller: kutuIciAdetController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Koli İçi Adet',
                      border: OutlineInputBorder(),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('İptal'),
            ),
            ElevatedButton(
              onPressed: () async {
                _urunler[index] = BolumUrunu(
                  kayitId: urun.kayitId,
                  urunId: urun.urunId,
                  urunAd: urun.urunAd,
                  sayimTipi: sayimTipi,
                  dara:
                      double.tryParse(
                        daraController.text.replaceAll(',', '.'),
                      ) ??
                      0,
                  paketAgirlik:
                      double.tryParse(
                        paketAgirlikController.text.replaceAll(',', '.'),
                      ) ??
                      0,
                  kutuIciAdet: double.tryParse(kutuIciAdetController.text) ?? 1,
                  siraNo: urun.siraNo,
                );
                await _bolumUrunleriniGuncelle();
                if (!mounted) return;
                Navigator.pop(context);
                setState(() {});
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _anaRenk,
                foregroundColor: Colors.white,
              ),
              child: const Text('Kaydet'),
            ),
          ],
        ),
      ),
    );
  }

  void _urunSilOnay(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ürün Kaldır'),
        content: Text(
          '${_urunler[index].urunAd} ürününü bu bölümden kaldırmak istiyor musunuz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () async {
              _urunler.removeAt(index);
              _controllersOlustur();
              await _bolumUrunleriniGuncelle();
              await _verileriYukle();
              if (!mounted) return;
              Navigator.pop(context);
              setState(() {});
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Kaldır'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    for (final c in _miktarControllers.values) c.dispose();
    for (final c in _ekstraControllers.values) c.dispose();
    for (final f in _focusNodes) f.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _arkaplan,
      appBar: AppBar(
        backgroundColor: _anaRenk,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.bolum.ad,
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
            Text(
              widget.sube.ad,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (_kaydedildi)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Icon(Icons.check_circle, color: Colors.white),
            ),
          if (_kaydediliyor)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.save, color: Colors.white),
            onPressed: _kaydediliyor ? null : _tumunuKaydet,
            tooltip: 'Kaydet',
          ),
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: _urunEkleDialog,
            tooltip: 'Ürün Ekle',
          ),
        ],
      ),
      body: _urunler.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Bu bölümde ürün yok',
                    style: TextStyle(color: _yaziAcik),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _urunEkleDialog,
                    icon: const Icon(Icons.add),
                    label: const Text('Ürün Ekle'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _anaRenk,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            )
          : ReorderableListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _urunler.length,
              onReorder: (oldIndex, newIndex) async {
                setState(() {
                  if (newIndex > oldIndex) newIndex--;
                  final item = _urunler.removeAt(oldIndex);
                  _urunler.insert(newIndex, item);
                });
                _controllersOlustur();
                await _bolumUrunleriniGuncelle();
                await _verileriYukle();
              },
              itemBuilder: (context, index) {
                final urun = _urunler[index];
                final miktar =
                    double.tryParse(
                      _miktarControllers[urun.kayitId]?.text.replaceAll(
                            ',',
                            '.',
                          ) ??
                          '',
                    ) ??
                    0;
                final ekstra =
                    double.tryParse(
                      _ekstraControllers[urun.kayitId]?.text.replaceAll(
                            ',',
                            '.',
                          ) ??
                          '',
                    ) ??
                    0;
                final toplam = urun.toplamHesapla(miktar, ekstra);

                return Container(
                  key: ValueKey(urun.kayitId),
                  margin: const EdgeInsets.only(bottom: 12),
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
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.drag_handle,
                            color: Colors.grey,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  urun.urunAd,
                                  style: const TextStyle(
                                    color: _yaziRenk,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  urun.birimAciklama,
                                  style: const TextStyle(
                                    color: _yaziAcik,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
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
                                  ? '${toplam.toStringAsFixed(urun.sonucBirimi == 'adet' ? 0 : 3)} ${urun.sonucBirimi}'
                                  : '-',
                              style: TextStyle(
                                color: toplam > 0 ? _anaRenk : Colors.grey,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            icon: const Icon(
                              Icons.edit,
                              color: _yaziAcik,
                              size: 18,
                            ),
                            onPressed: () => _urunDuzenleDialog(index),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.red,
                              size: 18,
                            ),
                            onPressed: () => _urunSilOnay(index),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: TextField(
                              controller: _miktarControllers[urun.kayitId],
                              focusNode: index < _focusNodes.length
                                  ? _focusNodes[index]
                                  : null,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              style: const TextStyle(
                                color: _yaziRenk,
                                fontSize: 20,
                              ),
                              textAlign: TextAlign.center,
                              decoration: InputDecoration(
                                labelText: urun.sayimTipi == 'tarti'
                                    ? 'Tartı (kg)'
                                    : urun.sayimTipi == 'paket'
                                    ? 'Paket Sayısı'
                                    : 'Koli Sayısı',
                                labelStyle: const TextStyle(
                                  color: _yaziAcik,
                                  fontSize: 12,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(
                                    color: _anaRenk,
                                    width: 2,
                                  ),
                                ),
                                filled: true,
                                fillColor: Colors.grey.shade50,
                              ),
                              onChanged: (_) {
                                setState(() {});
                                _otomatikKaydet(urun);
                              },
                              onSubmitted: (_) {
                                if (index < _focusNodes.length - 1) {
                                  _focusNodes[index + 1].requestFocus();
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 2,
                            child: TextField(
                              controller: _ekstraControllers[urun.kayitId],
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              style: const TextStyle(
                                color: Colors.orange,
                                fontSize: 20,
                              ),
                              textAlign: TextAlign.center,
                              decoration: InputDecoration(
                                labelText: urun.sayimTipi == 'koli'
                                    ? '+ Artık Adet'
                                    : '+ Ekstra kg',
                                labelStyle: const TextStyle(
                                  color: Colors.orange,
                                  fontSize: 12,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(
                                    color: Colors.orange,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(
                                    color: Colors.orange,
                                    width: 2,
                                  ),
                                ),
                                filled: true,
                                fillColor: Colors.orange.withValues(
                                  alpha: 0.05,
                                ),
                              ),
                              onChanged: (_) {
                                setState(() {});
                                _otomatikKaydet(urun);
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
