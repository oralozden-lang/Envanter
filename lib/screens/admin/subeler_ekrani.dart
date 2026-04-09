import 'package:flutter/material.dart';
import '../../models/sube.dart';
import '../../services/firebase_service.dart';
import '../sube_ana_ekrani.dart';

class SubelerEkrani extends StatefulWidget {
  const SubelerEkrani({super.key});

  @override
  State<SubelerEkrani> createState() => _SubelerEkraniState();
}

class _SubelerEkraniState extends State<SubelerEkrani> {
  final FirebaseService _service = FirebaseService();
  List<Sube> _subeler = [];
  bool _yukleniyor = true;

  @override
  void initState() {
    super.initState();
    _subeleriYukle();
  }

  Future<void> _subeleriYukle() async {
    setState(() => _yukleniyor = true);
    final subeler = await _service.subeleriGetir();
    setState(() {
      _subeler = subeler;
      _yukleniyor = false;
    });
  }

  void _subeDialogGoster({Sube? sube}) {
    final adController = TextEditingController(text: sube?.ad ?? '');
    bool aktif = sube?.aktif ?? true;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF2A2A3E),
          title: Text(
            sube == null ? 'Şube Ekle' : 'Şube Düzenle',
            style: const TextStyle(color: Colors.white),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: adController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Şube Adı',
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
                final yeniSube = Sube(
                  id: sube?.id ?? '',
                  ad: adController.text.trim(),
                  aktif: aktif,
                );
                if (sube == null) {
                  await _service.subeEkle(yeniSube);
                } else {
                  await _service.subeGuncelle(sube.id, yeniSube.toMap());
                }
                if (!mounted) return;
                Navigator.pop(context);
                _subeleriYukle();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                foregroundColor: Colors.white,
              ),
              child: Text(sube == null ? 'Ekle' : 'Güncelle'),
            ),
          ],
        ),
      ),
    );
  }

  void _subeSilOnay(Sube sube) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A3E),
        title: const Text('Şube Sil', style: TextStyle(color: Colors.white)),
        content: Text(
          '${sube.ad} şubesini silmek istediğinize emin misiniz?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () async {
              await _service.subeSil(sube.id);
              if (!mounted) return;
              Navigator.pop(context);
              _subeleriYukle();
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
                'Şubeler',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () => _subeDialogGoster(),
                icon: const Icon(Icons.add),
                label: const Text('Şube Ekle'),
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
                : _subeler.isEmpty
                ? const Center(
                    child: Text(
                      'Henüz şube eklenmemiş',
                      style: TextStyle(color: Colors.white54),
                    ),
                  )
                : ListView.builder(
                    itemCount: _subeler.length,
                    itemBuilder: (context, index) {
                      final sube = _subeler[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A2A3E),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: sube.aktif
                                ? const Color(0xFF6C63FF).withValues(alpha: 0.2)
                                : Colors.grey.withValues(alpha: 0.2),
                            child: Icon(
                              Icons.store,
                              color: sube.aktif
                                  ? const Color(0xFF6C63FF)
                                  : Colors.grey,
                            ),
                          ),
                          title: Text(
                            sube.ad,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            sube.aktif ? 'Aktif' : 'Pasif',
                            style: TextStyle(
                              color: sube.aktif ? Colors.green : Colors.red,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.open_in_new,
                                  color: Color(0xFF6C63FF),
                                ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          SubeSayimEkrani(sube: sube),
                                    ),
                                  );
                                },
                                tooltip: 'Şubeye Git',
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.white54,
                                ),
                                onPressed: () => _subeDialogGoster(sube: sube),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () => _subeSilOnay(sube),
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
