import 'package:flutter/material.dart';
import '../../models/kullanici.dart';
import '../../models/sube.dart';
import '../../models/rol.dart';
import '../../services/firebase_service.dart';

class KullanicilarEkrani extends StatefulWidget {
  const KullanicilarEkrani({super.key});

  @override
  State<KullanicilarEkrani> createState() => _KullanicilarEkraniState();
}

class _KullanicilarEkraniState extends State<KullanicilarEkrani> {
  final FirebaseService _service = FirebaseService();
  List<Kullanici> _kullanicilar = [];
  List<Sube> _subeler = [];
  List<Rol> _roller = [];
  bool _yukleniyor = true;

  @override
  void initState() {
    super.initState();
    _verileriYukle();
  }

  Future<void> _verileriYukle() async {
    setState(() => _yukleniyor = true);
    final results = await Future.wait([
      _service.kullanicilariGetir(),
      _service.subeleriGetir(),
      _service.rolleriGetir(),
    ]);
    setState(() {
      _kullanicilar = results[0] as List<Kullanici>;
      _subeler = results[1] as List<Sube>;
      _roller = results[2] as List<Rol>;
      _yukleniyor = false;
    });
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

  void _kullaniciDialogGoster({Kullanici? kullanici}) {
    final adController = TextEditingController(text: kullanici?.ad ?? '');
    final sifreController = TextEditingController(text: kullanici?.sifre ?? '');
    String secilenRolId = kullanici?.rolId ?? '';
    List<String> secilenSubeIds = List.from(kullanici?.subeIds ?? []);
    bool aktif = kullanici?.aktif ?? true;
    bool sifreGoster = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF2A2A3E),
          title: Text(
            kullanici == null ? 'Kullanıcı Ekle' : 'Kullanıcı Düzenle',
            style: const TextStyle(color: Colors.white),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: adController,
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDecoration('Kullanıcı Adı'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: sifreController,
                  obscureText: !sifreGoster,
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDecoration('Şifre').copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(
                        sifreGoster ? Icons.visibility_off : Icons.visibility,
                        color: Colors.white54,
                      ),
                      onPressed: () =>
                          setDialogState(() => sifreGoster = !sifreGoster),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Rol',
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E2E),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: DropdownButton<String>(
                    value: secilenRolId.isEmpty ? null : secilenRolId,
                    hint: const Text(
                      'Rol Seç',
                      style: TextStyle(color: Colors.white54),
                    ),
                    dropdownColor: const Color(0xFF2A2A3E),
                    isExpanded: true,
                    underline: const SizedBox(),
                    items: _roller
                        .map(
                          (rol) => DropdownMenuItem(
                            value: rol.id,
                            child: Text(
                              rol.ad,
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) =>
                        setDialogState(() => secilenRolId = val ?? ''),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Şubeler',
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
                const SizedBox(height: 4),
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
                      children: _subeler.map((sube) {
                        final secili = secilenSubeIds.contains(sube.id);
                        return CheckboxListTile(
                          value: secili,
                          title: Text(
                            sube.ad,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                          activeColor: const Color(0xFF6C63FF),
                          onChanged: (val) {
                            setDialogState(() {
                              if (val == true) {
                                secilenSubeIds.add(sube.id);
                              } else {
                                secilenSubeIds.remove(sube.id);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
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
                if (sifreController.text.trim().isEmpty) return;
                final yeniKullanici = Kullanici(
                  id: kullanici?.id ?? '',
                  ad: adController.text.trim(),
                  sifre: sifreController.text.trim(),
                  rolId: secilenRolId,
                  subeIds: secilenSubeIds,
                  aktif: aktif,
                );
                try {
                  if (kullanici == null) {
                    await _service.kullaniciEkle(yeniKullanici);
                  } else {
                    await _service.kullaniciGuncelle(
                      kullanici.id,
                      yeniKullanici.toMap(),
                    );
                  }
                } catch (e) {
                  print('HATA: $e');
                }
                if (!mounted) return;
                Navigator.pop(context);
                _verileriYukle();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                foregroundColor: Colors.white,
              ),
              child: Text(kullanici == null ? 'Ekle' : 'Güncelle'),
            ),
          ],
        ),
      ),
    );
  }

  void _kullaniciSilOnay(Kullanici kullanici) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A3E),
        title: const Text(
          'Kullanıcı Sil',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          '${kullanici.ad} kullanıcısını silmek istediğinize emin misiniz?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () async {
              await _service.kullaniciSil(kullanici.id);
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

  String _rolAdi(String rolId) {
    if (rolId == 'yonetici') return 'Yönetici';
    try {
      return _roller.firstWhere((r) => r.id == rolId).ad;
    } catch (e) {
      return 'Tanımsız';
    }
  }

  String _subeAdlari(List<String> subeIds) {
    if (subeIds.isEmpty) return 'Şube atanmamış';
    return subeIds
        .map((id) {
          try {
            return _subeler.firstWhere((s) => s.id == id).ad;
          } catch (e) {
            return '';
          }
        })
        .where((ad) => ad.isNotEmpty)
        .join(', ');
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
                'Kullanıcılar',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () => _kullaniciDialogGoster(),
                icon: const Icon(Icons.add),
                label: const Text('Kullanıcı Ekle'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: _yukleniyor
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
                  )
                : _kullanicilar.isEmpty
                ? const Center(
                    child: Text(
                      'Henüz kullanıcı eklenmemiş',
                      style: TextStyle(color: Colors.white54),
                    ),
                  )
                : ListView.builder(
                    itemCount: _kullanicilar.length,
                    itemBuilder: (context, index) {
                      final kullanici = _kullanicilar[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A2A3E),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: kullanici.aktif
                                ? const Color(0xFF6C63FF).withValues(alpha: 0.2)
                                : Colors.grey.withValues(alpha: 0.2),
                            child: Text(
                              kullanici.ad.isNotEmpty
                                  ? kullanici.ad[0].toUpperCase()
                                  : '?',
                              style: TextStyle(
                                color: kullanici.aktif
                                    ? const Color(0xFF6C63FF)
                                    : Colors.grey,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            kullanici.ad,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _rolAdi(kullanici.rolId),
                                style: const TextStyle(
                                  color: Color(0xFF6C63FF),
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                _subeAdlari(kullanici.subeIds),
                                style: const TextStyle(
                                  color: Colors.white54,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          isThreeLine: true,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (!kullanici.aktif)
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
                                onPressed: () => _kullaniciDialogGoster(
                                  kullanici: kullanici,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () => _kullaniciSilOnay(kullanici),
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
