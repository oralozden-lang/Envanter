import 'package:flutter/material.dart';
import '../../models/rol.dart';
import '../../services/firebase_service.dart';

class RollerEkrani extends StatefulWidget {
  const RollerEkrani({super.key});

  @override
  State<RollerEkrani> createState() => _RollerEkraniState();
}

class _RollerEkraniState extends State<RollerEkrani> {
  final FirebaseService _service = FirebaseService();
  List<Rol> _roller = [];
  bool _yukleniyor = true;

  // Tanımlı yetkiler listesi
  final List<Map<String, String>> _yetkiler = [
    {'key': 'subeGor', 'label': 'Şubeleri Görüntüle'},
    {'key': 'kullaniciEkle', 'label': 'Kullanıcı Ekle/Düzenle'},
    {'key': 'kullaniciSil', 'label': 'Kullanıcı Sil'},
    {'key': 'urunGor', 'label': 'Ürünleri Görüntüle'},
    {'key': 'urunEkle', 'label': 'Ürün Ekle/Düzenle'},
    {'key': 'sayimYap', 'label': 'Sayım Yap'},
    {'key': 'sayimGor', 'label': 'Sayımları Görüntüle'},
    {'key': 'sktGor', 'label': 'SKT Takibi'},
    {'key': 'sktEkle', 'label': 'SKT Girişi Yap'},
    {'key': 'siparisGor', 'label': 'Sipariş Tahmini Görüntüle'},
    {'key': 'raporGor', 'label': 'Raporları Görüntüle'},
    {'key': 'ayarlar', 'label': 'Ayarları Düzenle'},
  ];

  @override
  void initState() {
    super.initState();
    _rolleriYukle();
  }

  Future<void> _rolleriYukle() async {
    setState(() => _yukleniyor = true);
    final roller = await _service.rolleriGetir();
    setState(() {
      _roller = roller;
      _yukleniyor = false;
    });
  }

  void _rolDialogGoster({Rol? rol}) {
    final adController = TextEditingController(text: rol?.ad ?? '');
    Map<String, bool> yetkiler = {};

    // Mevcut yetkileri yükle
    for (var yetki in _yetkiler) {
      yetkiler[yetki['key']!] = rol?.yetkiler[yetki['key']!] ?? false;
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF2A2A3E),
          title: Text(
            rol == null ? 'Rol Ekle' : 'Rol Düzenle',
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
                  decoration: InputDecoration(
                    labelText: 'Rol Adı',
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
                const SizedBox(height: 16),
                const Text(
                  'Yetkiler',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: _yetkiler.map((yetki) {
                    return CheckboxListTile(
                      value: yetkiler[yetki['key']!] ?? false,
                      title: Text(
                        yetki['label']!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                      activeColor: const Color(0xFF6C63FF),
                      contentPadding: EdgeInsets.zero,
                      onChanged: (val) {
                        setDialogState(() {
                          yetkiler[yetki['key']!] = val ?? false;
                        });
                      },
                    );
                  }).toList(),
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
                final yeniRol = Rol(
                  id: rol?.id ?? '',
                  ad: adController.text.trim(),
                  yetkiler: yetkiler,
                );
                if (rol == null) {
                  await _service.rolEkle(yeniRol);
                } else {
                  await _service.rolGuncelle(rol.id, yeniRol.toMap());
                }
                if (!mounted) return;
                Navigator.pop(context);
                _rolleriYukle();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                foregroundColor: Colors.white,
              ),
              child: Text(rol == null ? 'Ekle' : 'Güncelle'),
            ),
          ],
        ),
      ),
    );
  }

  void _rolSilOnay(Rol rol) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A3E),
        title: const Text('Rol Sil', style: TextStyle(color: Colors.white)),
        content: Text(
          '${rol.ad} rolünü silmek istediğinize emin misiniz?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () async {
              await _service.rolSil(rol.id);
              if (!mounted) return;
              Navigator.pop(context);
              _rolleriYukle();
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
                'Roller & Yetkiler',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () => _rolDialogGoster(),
                icon: const Icon(Icons.add),
                label: const Text('Rol Ekle'),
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
                : _roller.isEmpty
                ? const Center(
                    child: Text(
                      'Henüz rol eklenmemiş',
                      style: TextStyle(color: Colors.white54),
                    ),
                  )
                : ListView.builder(
                    itemCount: _roller.length,
                    itemBuilder: (context, index) {
                      final rol = _roller[index];
                      final aktifYetkiler = rol.yetkiler.entries
                          .where((e) => e.value)
                          .length;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A2A3E),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: const Color(
                              0xFF6C63FF,
                            ).withValues(alpha: 0.2),
                            child: const Icon(
                              Icons.admin_panel_settings,
                              color: Color(0xFF6C63FF),
                            ),
                          ),
                          title: Text(
                            rol.ad,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            '$aktifYetkiler yetki aktif',
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.white54,
                                ),
                                onPressed: () => _rolDialogGoster(rol: rol),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () => _rolSilOnay(rol),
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
