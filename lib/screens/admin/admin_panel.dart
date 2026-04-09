import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import 'subeler_ekrani.dart';
import 'kullanicilar_ekrani.dart';
import 'roller_ekrani.dart';
import 'urunler_ekrani.dart';
import 'ayarlar_ekrani.dart';

class AdminPanel extends StatefulWidget {
  const AdminPanel({super.key});

  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> {
  int _secilenIndex = 0;

  final List<Map<String, dynamic>> _menuler = [
    {'ikon': Icons.store, 'baslik': 'Şubeler'},
    {'ikon': Icons.people, 'baslik': 'Kullanıcılar'},
    {'ikon': Icons.admin_panel_settings, 'baslik': 'Roller'},
    {'ikon': Icons.inventory, 'baslik': 'Ürünler'},
    {'ikon': Icons.settings, 'baslik': 'Ayarlar'},
    {'ikon': Icons.bar_chart, 'baslik': 'Raporlar'},
  ];

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final ekranGenisligi = MediaQuery.of(context).size.width;
    final mobilMi = ekranGenisligi < 768;

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2E),
      appBar: mobilMi
          ? AppBar(
              backgroundColor: const Color(0xFF2A2A3E),
              title: Text(
                _menuler[_secilenIndex]['baslik'],
                style: const TextStyle(color: Colors.white),
              ),
              iconTheme: const IconThemeData(color: Colors.white),
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: () => authService.cikisYap(),
                  tooltip: 'Çıkış',
                ),
              ],
            )
          : null,
      drawer: mobilMi ? _menuCekmecu(authService) : null,
      body: Row(
        children: [
          if (!mobilMi) _yanMenu(authService),
          Expanded(child: _icerik()),
        ],
      ),
    );
  }

  Widget _yanMenu(AuthService authService) {
    return Container(
      width: 220,
      color: const Color(0xFF2A2A3E),
      child: Column(
        children: [
          const SizedBox(height: 40),
          const Icon(
            Icons.inventory_2_rounded,
            size: 48,
            color: Color(0xFF6C63FF),
          ),
          const SizedBox(height: 8),
          const Text(
            'Envanter',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Yönetici Paneli',
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
          const SizedBox(height: 32),
          Expanded(
            child: ListView.builder(
              itemCount: _menuler.length,
              itemBuilder: (context, index) => _menuItem(index),
            ),
          ),
          const Divider(color: Colors.white24),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Çıkış', style: TextStyle(color: Colors.red)),
            onTap: () => authService.cikisYap(),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _menuCekmecu(AuthService authService) {
    return Drawer(
      backgroundColor: const Color(0xFF2A2A3E),
      child: Column(
        children: [
          const SizedBox(height: 60),
          const Icon(
            Icons.inventory_2_rounded,
            size: 48,
            color: Color(0xFF6C63FF),
          ),
          const SizedBox(height: 8),
          const Text(
            'Envanter',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 32),
          Expanded(
            child: ListView.builder(
              itemCount: _menuler.length,
              itemBuilder: (context, index) => _menuItem(index),
            ),
          ),
          const Divider(color: Colors.white24),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Çıkış', style: TextStyle(color: Colors.red)),
            onTap: () => authService.cikisYap(),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _menuItem(int index) {
    final secili = _secilenIndex == index;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: secili
            ? const Color(0xFF6C63FF).withValues(alpha: 0.2)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(
          _menuler[index]['ikon'],
          color: secili ? const Color(0xFF6C63FF) : Colors.white54,
        ),
        title: Text(
          _menuler[index]['baslik'],
          style: TextStyle(
            color: secili ? const Color(0xFF6C63FF) : Colors.white,
            fontWeight: secili ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        onTap: () {
          setState(() => _secilenIndex = index);
          if (MediaQuery.of(context).size.width < 768) {
            Navigator.pop(context);
          }
        },
      ),
    );
  }

  Widget _icerik() {
    switch (_secilenIndex) {
      case 0:
        return const SubelerEkrani();
      case 1:
        return const KullanicilarEkrani();
      case 2:
        return const RollerEkrani();
      case 3:
        return const UrunlerEkrani();
      case 4:
        return const AyarlarEkrani();
      case 5:
        return const Center(
          child: Text(
            'Raporlar yakında...',
            style: TextStyle(color: Colors.white54, fontSize: 24),
          ),
        );
      default:
        return const SizedBox();
    }
  }
}
