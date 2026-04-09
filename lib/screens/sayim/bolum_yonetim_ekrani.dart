import 'package:flutter/material.dart';
import '../../models/bolum.dart';
import '../../models/urun.dart';
import '../../models/sube.dart';
import '../../services/firebase_service.dart';

class BolumYonetimEkrani extends StatefulWidget {
  final Sube sube;

  const BolumYonetimEkrani({super.key, required this.sube});

  @override
  State<BolumYonetimEkrani> createState() => _BolumYonetimEkraniState();
}

class _BolumYonetimEkraniState extends State<BolumYonetimEkrani> {
  final FirebaseService _service = FirebaseService();
  List<Bolum> _bolumler = [];
  List<Urun> _tumUrunler = [];
  bool _yukleniyor = true;

  @override
  void initState() {
    super.initState();
    _verileriYukle();
  }

  Future<void> _verileriYukle() async {
    setState(() => _yukleniyor = true);
    final results = await Future.wait([
      _service.bolumleriGetir(widget.sube.id),
      _service.urunleriGetir(),
    ]);
    setState(() {
      _bolumler = results[0] as List<Bolum>;
      _tumUrunler = (results[1] as List<Urun>).where((u) => u.aktif).toList();
      _yukleniyor = false;
    });
  }

  void _bolumDialogGoster({Bolum? bolum}) {
    final adController = TextEditingController(text: bolum?.ad ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A3E),
        title: Text(
          bolum == null ? 'Bölüm Ekle' : 'Bölüm Düzenle',
          style: const TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: adController,
          style: const TextStyle(color: Colors.white),
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(
            labelText: 'Bölüm Adı',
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
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () async {
              if (adController.text.trim().isEmpty) return;
              if (bolum == null) {
                final yeniBolum = Bolum(
                  id: '',
                  ad: adController.text.trim().toUpperCase(),
                  siraNo: _bolumler.length,
                  urunler: [],
                );
                await _service.bolumEkle(widget.sube.id, yeniBolum);
              } else {
                await _service.bolumGuncelle(widget.sube.id, bolum.id, {
                  'ad': adController.text.trim().toUpperCase(),
                });
              }
              if (!mounted) return;
              Navigator.pop(context);
              _verileriYukle();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C63FF),
              foregroundColor: Colors.white,
            ),
            child: Text(bolum == null ? 'Ekle' : 'Güncelle'),
          ),
        ],
      ),
    );
  }

  void _bolumSilOnay(Bolum bolum) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A3E),
        title: const Text('Bölüm Sil', style: TextStyle(color: Colors.white)),
        content: Text(
          '${bolum.ad} bölümünü silmek istediğinize emin misiniz?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () async {
              await _service.bolumSil(widget.sube.id, bolum.id);
              if (!mounted) return;
              Navigator.pop(context);
              _verileriYukle();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
  }

  void _bolumUrunleriDuzenle(Bolum bolum) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BolumUrunEkrani(
          sube: widget.sube,
          bolum: bolum,
          tumUrunler: _tumUrunler,
          onGuncellendi: _verileriYukle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2A2A3E),
        title: Text(
          '${widget.sube.ad} - Bölümler',
          style: const TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () => _bolumDialogGoster(),
            tooltip: 'Bölüm Ekle',
          ),
        ],
      ),
      body: _yukleniyor
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
            )
          : _bolumler.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Henüz bölüm eklenmemiş',
                    style: TextStyle(color: Colors.white54, fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => _bolumDialogGoster(),
                    icon: const Icon(Icons.add),
                    label: const Text('Bölüm Ekle'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C63FF),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _bolumler.length,
              itemBuilder: (context, index) {
                final bolum = _bolumler[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A3E),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFF6C63FF),
                      child: Icon(Icons.storage, color: Colors.white),
                    ),
                    title: Text(
                      bolum.ad,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      '${bolum.urunler.length} ürün',
                      style: const TextStyle(color: Colors.white54),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.list_alt,
                            color: Color(0xFF6C63FF),
                          ),
                          onPressed: () => _bolumUrunleriDuzenle(bolum),
                          tooltip: 'Ürünleri Düzenle',
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.white54),
                          onPressed: () => _bolumDialogGoster(bolum: bolum),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _bolumSilOnay(bolum),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class BolumUrunEkrani extends StatefulWidget {
  final Sube sube;
  final Bolum bolum;
  final List<Urun> tumUrunler;
  final VoidCallback onGuncellendi;

  const BolumUrunEkrani({
    super.key,
    required this.sube,
    required this.bolum,
    required this.tumUrunler,
    required this.onGuncellendi,
  });

  @override
  State<BolumUrunEkrani> createState() => _BolumUrunEkraniState();
}

class _BolumUrunEkraniState extends State<BolumUrunEkrani> {
  final FirebaseService _service = FirebaseService();
  late List<BolumUrunu> _urunler;

  @override
  void initState() {
    super.initState();
    _urunler = List.from(widget.bolum.urunler);
  }

  void _urunEkleDialog() {
    Urun? secilenUrun;
    String birimTipi = 'adet';
    final daraController = TextEditingController();
    final kutuIciAdetController = TextEditingController();
    final kutuIciAgirlikController = TextEditingController();
    String aramaMetni = '';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          final filtrelenmis = widget.tumUrunler
              .where(
                (u) => u.ad.toLowerCase().contains(aramaMetni.toLowerCase()),
              )
              .toList();

          return AlertDialog(
            backgroundColor: const Color(0xFF2A2A3E),
            title: const Text(
              'Ürün Ekle',
              style: TextStyle(color: Colors.white),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Ürün Arama
                  TextField(
                    onChanged: (val) => setDialogState(() => aramaMetni = val),
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Ürün Ara',
                      labelStyle: const TextStyle(color: Colors.white54),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Colors.white54,
                      ),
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
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    constraints: const BoxConstraints(maxHeight: 150),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E2E),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: filtrelenmis.map((urun) {
                          final secili = secilenUrun?.id == urun.id;
                          return ListTile(
                            title: Text(
                              urun.ad,
                              style: TextStyle(
                                color: secili
                                    ? const Color(0xFF6C63FF)
                                    : Colors.white,
                                fontSize: 14,
                              ),
                            ),
                            selected: secili,
                            onTap: () =>
                                setDialogState(() => secilenUrun = urun),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Birim Tipi
                  const Text(
                    'Birim Tipi',
                    style: TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setDialogState(() => birimTipi = 'adet'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: birimTipi == 'adet'
                                  ? const Color(0xFF6C63FF)
                                  : const Color(0xFF1E1E2E),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.white24),
                            ),
                            child: const Text(
                              'Adet',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: GestureDetector(
                          onTap: () =>
                              setDialogState(() => birimTipi = 'agirlik'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: birimTipi == 'agirlik'
                                  ? const Color(0xFF6C63FF)
                                  : const Color(0xFF1E1E2E),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.white24),
                            ),
                            child: const Text(
                              'Ağırlık',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (birimTipi == 'agirlik')
                    TextField(
                      controller: daraController,
                      style: const TextStyle(color: Colors.white),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: _inputDecoration('Dara (kg)'),
                    ),
                  if (birimTipi == 'adet') ...[
                    TextField(
                      controller: kutuIciAdetController,
                      style: const TextStyle(color: Colors.white),
                      keyboardType: TextInputType.number,
                      decoration: _inputDecoration('Kutu İçi Adet'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: kutuIciAgirlikController,
                      style: const TextStyle(color: Colors.white),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: _inputDecoration(
                        'Kutu İçi Ağırlık (kg) - opsiyonel',
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'İptal',
                  style: TextStyle(color: Colors.white54),
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (secilenUrun == null) return;
                  final yeniUrun = BolumUrunu(
                    urunId: secilenUrun!.id,
                    urunAd: secilenUrun!.ad,
                    birimTipi: birimTipi,
                    dara: double.tryParse(daraController.text) ?? 0,
                    kutuIciAdet:
                        double.tryParse(kutuIciAdetController.text) ?? 1,
                    kutuIciAgirlik:
                        double.tryParse(kutuIciAgirlikController.text) ?? 0,
                    siraNo: _urunler.length,
                  );
                  _urunler.add(yeniUrun);
                  await _kaydet();
                  if (!mounted) return;
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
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

  Future<void> _kaydet() async {
    for (int i = 0; i < _urunler.length; i++) {
      _urunler[i].siraNo = i;
    }
    await _service.bolumGuncelle(widget.sube.id, widget.bolum.id, {
      'urunler': _urunler.map((u) => u.toMap()).toList(),
    });
    widget.onGuncellendi();
    setState(() {});
  }

  void _urunSil(int index) {
    setState(() => _urunler.removeAt(index));
    _kaydet();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2A2A3E),
        title: Text(
          '${widget.bolum.ad} - Ürünler',
          style: const TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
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
                    'Bu bölümde henüz ürün yok',
                    style: TextStyle(color: Colors.white54),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _urunEkleDialog,
                    icon: const Icon(Icons.add),
                    label: const Text('Ürün Ekle'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C63FF),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            )
          : ReorderableListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _urunler.length,
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  if (newIndex > oldIndex) newIndex--;
                  final item = _urunler.removeAt(oldIndex);
                  _urunler.insert(newIndex, item);
                });
                _kaydet();
              },
              itemBuilder: (context, index) {
                final urun = _urunler[index];
                return Container(
                  key: ValueKey(urun.urunId + index.toString()),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A3E),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: const Icon(
                      Icons.drag_handle,
                      color: Colors.white54,
                    ),
                    title: Text(
                      urun.urunAd,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      urun.birimTipi == 'agirlik'
                          ? 'Ağırlık | Dara: ${urun.dara} kg'
                          : 'Adet | Kutu içi: ${urun.kutuIciAdet.toInt()} adet',
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _urunSil(index),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
