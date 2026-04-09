import 'package:flutter/material.dart';
import '../../models/urun.dart';
import '../../services/firebase_service.dart';

class UrunlerEkrani extends StatefulWidget {
  const UrunlerEkrani({super.key});

  @override
  State<UrunlerEkrani> createState() => _UrunlerEkraniState();
}

class _UrunlerEkraniState extends State<UrunlerEkrani> {
  final FirebaseService _service = FirebaseService();
  List<Urun> _urunler = [];
  bool _yukleniyor = true;
  String _aramaMetni = '';

  @override
  void initState() {
    super.initState();
    _urunleriYukle();
  }

  Future<void> _urunleriYukle() async {
    setState(() => _yukleniyor = true);
    final urunler = await _service.urunleriGetir();
    urunler.sort((a, b) => a.ad.compareTo(b.ad));
    setState(() {
      _urunler = urunler;
      _yukleniyor = false;
    });
  }

  List<Urun> get _filtrelenmisUrunler {
    if (_aramaMetni.isEmpty) return _urunler;
    return _urunler
        .where((u) => u.ad.toLowerCase().contains(_aramaMetni.toLowerCase()))
        .toList();
  }

  void _urunDialogGoster({Urun? urun}) {
    final adController = TextEditingController(text: urun?.ad ?? '');
    final sktController = TextEditingController(
      text: urun?.sktGunSayisi == 0 ? '' : urun?.sktGunSayisi.toString() ?? '',
    );
    bool aktif = urun?.aktif ?? true;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF2A2A3E),
          title: Text(
            urun == null ? 'Ürün Ekle' : 'Ürün Düzenle',
            style: const TextStyle(color: Colors.white),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: adController,
                style: const TextStyle(color: Colors.white),
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: 'Ürün Adı',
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
              const SizedBox(height: 12),
              TextField(
                controller: sktController,
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'SKT Gün Sayısı (0 = SKT yok)',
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
                  suffixText: 'gün',
                  suffixStyle: const TextStyle(color: Colors.white54),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Aktif', style: TextStyle(color: Colors.white)),
                  const Spacer(),
                  Switch(
                    value: aktif,
                    onChanged: (val) => setDialogState(() => aktif = val),
                    activeColor: const Color(0xFF6C63FF),
                  ),
                ],
              ),
            ],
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
                if (adController.text.trim().isEmpty) return;
                final yeniUrun = Urun(
                  id: urun?.id ?? '',
                  ad: adController.text.trim().toUpperCase(),
                  sktGunSayisi: int.tryParse(sktController.text.trim()) ?? 0,
                  aktif: aktif,
                );
                if (urun == null) {
                  await _service.urunEkle(yeniUrun);
                } else {
                  await _service.urunGuncelle(urun.id, yeniUrun.toMap());
                }
                if (!mounted) return;
                Navigator.pop(context);
                _urunleriYukle();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                foregroundColor: Colors.white,
              ),
              child: Text(urun == null ? 'Ekle' : 'Güncelle'),
            ),
          ],
        ),
      ),
    );
  }

  void _urunSilOnay(Urun urun) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A3E),
        title: const Text('Ürün Sil', style: TextStyle(color: Colors.white)),
        content: Text(
          '${urun.ad} ürününü silmek istediğinize emin misiniz?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () async {
              await _service.urunSil(urun.id);
              if (!mounted) return;
              Navigator.pop(context);
              _urunleriYukle();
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

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Ürünler',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () => _urunDialogGoster(),
                icon: const Icon(Icons.add),
                label: const Text('Ürün Ekle'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            onChanged: (val) => setState(() => _aramaMetni = val),
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Ürün ara...',
              hintStyle: const TextStyle(color: Colors.white38),
              prefixIcon: const Icon(Icons.search, color: Colors.white38),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Colors.white24),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFF6C63FF)),
              ),
              filled: true,
              fillColor: const Color(0xFF2A2A3E),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _yukleniyor
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
                  )
                : _filtrelenmisUrunler.isEmpty
                ? const Center(
                    child: Text(
                      'Ürün bulunamadı',
                      style: TextStyle(color: Colors.white54),
                    ),
                  )
                : ListView.builder(
                    itemCount: _filtrelenmisUrunler.length,
                    itemBuilder: (context, index) {
                      final urun = _filtrelenmisUrunler[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A2A3E),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: urun.aktif
                                ? const Color(0xFF6C63FF).withValues(alpha: 0.2)
                                : Colors.grey.withValues(alpha: 0.2),
                            child: Icon(
                              Icons.inventory,
                              color: urun.aktif
                                  ? const Color(0xFF6C63FF)
                                  : Colors.grey,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            urun.ad,
                            style: TextStyle(
                              color: urun.aktif ? Colors.white : Colors.white38,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            urun.sktGunSayisi > 0
                                ? 'SKT: ${urun.sktGunSayisi} gün'
                                : 'SKT takibi yok',
                            style: TextStyle(
                              color: urun.sktGunSayisi > 0
                                  ? Colors.orange
                                  : Colors.white54,
                              fontSize: 12,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (!urun.aktif)
                                const Padding(
                                  padding: EdgeInsets.only(right: 8),
                                  child: Text(
                                    'Pasif',
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.white54,
                                ),
                                onPressed: () => _urunDialogGoster(urun: urun),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () => _urunSilOnay(urun),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
