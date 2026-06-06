import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/firebase_service.dart';
import '../models/sube.dart';
import '../models/bolum.dart';
import '../models/urun.dart';
import 'sayim/sayim_ekrani.dart';
import 'sayim/sayim_sonuc_ekrani.dart';

// ─── RENKLER ─────────────────────────────────────────────
const anaRenk = Color(0xFF2196F3);
const arkaplan = Color(0xFFE8F4FD);
const kartRenk = Colors.white;
const yaziRenk = Color(0xFF1A1A2E);
const yaziAcik = Color(0xFF666666);

class SubeAnaEkrani extends StatefulWidget {
  const SubeAnaEkrani({super.key});

  @override
  State<SubeAnaEkrani> createState() => _SubeAnaEkraniState();
}

class _SubeAnaEkraniState extends State<SubeAnaEkrani> {
  final FirebaseService _service = FirebaseService();
  List<Sube> _subeler = [];
  bool _yukleniyor = true;

  @override
  void initState() {
    super.initState();
    _subeleriYukle();
  }

  Future<void> _subeleriYukle() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final kullanici = authService.aktifKullanici;
    if (kullanici == null) return;

    setState(() => _yukleniyor = true);

    final tumSubeler = await _service.subeleriGetir();
    final kullaniciSubeleri = tumSubeler
        .where((s) => kullanici.subeIds.contains(s.id) && s.aktif)
        .toList();

    setState(() {
      _subeler = kullaniciSubeleri;
      _yukleniyor = false;
    });

    if (kullaniciSubeleri.length == 1) {
      _subeGir(kullaniciSubeleri.first);
    }
  }

  void _subeGir(Sube sube) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SubeBolumlerEkrani(sube: sube)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);

    return Scaffold(
      backgroundColor: arkaplan,
      appBar: AppBar(
        backgroundColor: anaRenk,
        title: const Text('Şube Seçin', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () => authService.cikisYap(),
          ),
        ],
      ),
      body: _yukleniyor
          ? const Center(child: CircularProgressIndicator(color: anaRenk))
          : _subeler.isEmpty
          ? const Center(
              child: Text(
                'Size atanmış şube bulunmuyor.\nLütfen yönetici ile iletişime geçin.',
                style: TextStyle(color: yaziAcik),
                textAlign: TextAlign.center,
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _subeler.length,
              itemBuilder: (context, index) {
                final sube = _subeler[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: kartRenk,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ListTile(
                    onTap: () => _subeGir(sube),
                    leading: const CircleAvatar(
                      backgroundColor: anaRenk,
                      child: Icon(Icons.store, color: Colors.white),
                    ),
                    title: Text(
                      sube.ad,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: yaziRenk,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      color: yaziAcik,
                      size: 16,
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// ─── BÖLÜMLER EKRANI ─────────────────────────────────────
class SubeBolumlerEkrani extends StatefulWidget {
  final Sube sube;

  const SubeBolumlerEkrani({super.key, required this.sube});

  @override
  State<SubeBolumlerEkrani> createState() => _SubeBolumlerEkraniState();
}

class _SubeBolumlerEkraniState extends State<SubeBolumlerEkrani> {
  final FirebaseService _service = FirebaseService();
  List<Bolum> _bolumler = [];
  bool _yukleniyor = true;
  bool _gunKapali = false;
  String _tarih = '';

  @override
  void initState() {
    super.initState();
    _verileriYukle();
  }

  Future<void> _verileriYukle({String? tarihOverride}) async {
    setState(() => _yukleniyor = true);
    final ayarlar = await _service.ayarlariGetir();

    String tarih;
    if (tarihOverride != null) {
      tarih = tarihOverride;
    } else {
      // Bugünün tarihi
      final bugun = _service.guncelTarihiGetir(ayarlar.gunKapanisSaati);
      // Bugün kapandıysa yarının tarihini aç
      final bugunKapali = await _service.gunKapaliMi(widget.sube.id, bugun);
      if (bugunKapali) {
        final parcalar = bugun.split('-');
        final dt = DateTime(
          int.parse(parcalar[0]),
          int.parse(parcalar[1]),
          int.parse(parcalar[2]),
        ).add(const Duration(days: 1));
        tarih =
            '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
      } else {
        tarih = bugun;
      }
    }

    final bolumler = await _service.bolumleriGetir(widget.sube.id);
    final gunKapali = await _service.gunKapaliMi(widget.sube.id, tarih);

    setState(() {
      _tarih = tarih;
      _bolumler = bolumler;
      _gunKapali = gunKapali;
      _yukleniyor = false;
    });
  }

  void _bolumEkleDialog() {
    final adController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bölüm Ekle'),
        content: TextField(
          controller: adController,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            labelText: 'Bölüm Adı',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (adController.text.trim().isEmpty) return;
              final yeniBolum = Bolum(
                id: '',
                ad: adController.text.trim().toUpperCase(),
                siraNo: _bolumler.length,
                urunler: [],
              );
              await _service.bolumEkle(widget.sube.id, yeniBolum);
              if (!mounted) return;
              Navigator.pop(context);
              _verileriYukle();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: anaRenk,
              foregroundColor: Colors.white,
            ),
            child: const Text('Ekle'),
          ),
        ],
      ),
    );
  }

  void _bolumDuzenleDialog(Bolum bolum) {
    final adController = TextEditingController(text: bolum.ad);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bölüm Düzenle'),
        content: TextField(
          controller: adController,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            labelText: 'Bölüm Adı',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (adController.text.trim().isEmpty) return;
              await _service.bolumGuncelle(widget.sube.id, bolum.id, {
                'ad': adController.text.trim().toUpperCase(),
              });
              if (!mounted) return;
              Navigator.pop(context);
              _verileriYukle();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: anaRenk,
              foregroundColor: Colors.white,
            ),
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }

  void _bolumSilOnay(Bolum bolum) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bölüm Sil'),
        content: Text('${bolum.ad} bölümünü silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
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

  Future<void> _sonucSayfasinaGit() async {
    final kapandi = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => SayimSonucEkrani(
          sube: widget.sube,
          tarih: _tarih,
          gunKapali: _gunKapali,
        ),
      ),
    );
    if (kapandi == true) {
      _verileriYukle();
    }
  }

  Future<void> _tarihSec(BuildContext context) async {
    final simdi = DateTime.now();
    final secilen = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_tarih) ?? simdi,
      firstDate: simdi.subtract(const Duration(days: 90)),
      lastDate: simdi.add(const Duration(days: 1)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: anaRenk,
            onPrimary: Colors.white,
            surface: Color(0xFF2A2A3E),
            onSurface: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (secilen != null) {
      final yeniTarih =
          '${secilen.year}-${secilen.month.toString().padLeft(2, '0')}-${secilen.day.toString().padLeft(2, '0')}';
      final kapali = await _service.gunKapaliMi(widget.sube.id, yeniTarih);
      if (!mounted) return;
      if (kapali) {
        await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (_) => SayimSonucEkrani(
              sube: widget.sube,
              tarih: yeniTarih,
              gunKapali: true,
            ),
          ),
        );
      } else {
        _verileriYukle(tarihOverride: yeniTarih);
      }
    }
  }

  Future<void> _duzenlemeAc() async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Düzenlemeyi Aç'),
        content: const Text(
          'Kapalı günü düzenleme için açmak istiyor musunuz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: anaRenk,
              foregroundColor: Colors.white,
            ),
            child: const Text('Aç'),
          ),
        ],
      ),
    );
    if (onay == true) {
      await _service.duzenlemeAc(widget.sube.id, _tarih);
      setState(() => _gunKapali = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);

    return Scaffold(
      backgroundColor: arkaplan,
      appBar: AppBar(
        backgroundColor: anaRenk,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.sube.ad,
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
            Text(
              _tarih,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today, color: Colors.white),
            tooltip: 'Tarih Seç',
            onPressed: () => _tarihSec(context),
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              authService.cikisYap();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
        ],
      ),
      body: _yukleniyor
          ? const Center(child: CircularProgressIndicator(color: anaRenk))
          : Column(
              children: [
                // Gün durumu banner
                if (_gunKapali)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    color: Colors.orange.shade100,
                    child: Row(
                      children: [
                        const Icon(Icons.lock, color: Colors.orange, size: 16),
                        const SizedBox(width: 8),
                        const Text(
                          'Gün kapatılmış',
                          style: TextStyle(color: Colors.orange),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: _duzenlemeAc,
                          child: const Text(
                            'Düzenlemeyi Aç',
                            style: TextStyle(color: Colors.orange),
                          ),
                        ),
                      ],
                    ),
                  ),
                // Bölüm ekle butonu
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _gunKapali ? null : _bolumEkleDialog,
                      icon: const Icon(Icons.add),
                      label: const Text('Bölüm Ekle'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: anaRenk,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // Bölüm listesi
                Expanded(
                  child: _bolumler.isEmpty
                      ? const Center(
                          child: Text(
                            'Henüz bölüm eklenmemiş',
                            style: TextStyle(color: yaziAcik),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _bolumler.length,
                          itemBuilder: (context, index) {
                            final bolum = _bolumler[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                color: kartRenk,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.06),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ListTile(
                                onTap: _gunKapali
                                    ? null
                                    : () async {
                                        await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => SayimEkrani(
                                              sube: widget.sube,
                                              bolum: bolum,
                                              tarih: _tarih,
                                            ),
                                          ),
                                        );
                                        _verileriYukle();
                                      },
                                leading: CircleAvatar(
                                  backgroundColor: _gunKapali
                                      ? Colors.grey.shade200
                                      : anaRenk.withValues(alpha: 0.15),
                                  child: Icon(
                                    Icons.storage,
                                    color: _gunKapali ? Colors.grey : anaRenk,
                                  ),
                                ),
                                title: Text(
                                  bolum.ad,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: _gunKapali ? Colors.grey : yaziRenk,
                                  ),
                                ),
                                subtitle: Text(
                                  '${bolum.urunler.length} ürün',
                                  style: const TextStyle(color: yaziAcik),
                                ),
                                trailing: _gunKapali
                                    ? null
                                    : Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: const Icon(
                                              Icons.edit,
                                              color: yaziAcik,
                                              size: 20,
                                            ),
                                            onPressed: () =>
                                                _bolumDuzenleDialog(bolum),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.delete,
                                              color: Colors.red,
                                              size: 20,
                                            ),
                                            onPressed: () =>
                                                _bolumSilOnay(bolum),
                                          ),
                                        ],
                                      ),
                              ),
                            );
                          },
                        ),
                ),
                // Sonuçları Gör butonu
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _sonucSayfasinaGit,
                      icon: const Icon(Icons.bar_chart),
                      label: const Text('Sonuçları Gör'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

// SubeSayimEkrani - admin panelinden erişim için
class SubeSayimEkrani extends StatelessWidget {
  final Sube sube;
  const SubeSayimEkrani({super.key, required this.sube});

  @override
  Widget build(BuildContext context) {
    return SubeBolumlerEkrani(sube: sube);
  }
}
