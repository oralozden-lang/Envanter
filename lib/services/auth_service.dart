import 'package:flutter/foundation.dart';
import '../models/kullanici.dart';
import 'firebase_service.dart';

class AuthService extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();

  Kullanici? _aktifKullanici;

  Kullanici? get aktifKullanici => _aktifKullanici;
  bool get girisYapildi => _aktifKullanici != null;
  bool get yoneticiMi => _aktifKullanici?.rolId == 'yonetici';

  Future<bool> girisYap(String ad, String sifre) async {
    try {
      final kullanici = await _firebaseService.girisYap(ad, sifre);
      if (kullanici != null) {
        _aktifKullanici = kullanici;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  void cikisYap() {
    _aktifKullanici = null;
    notifyListeners();
  }

  bool yetkiVar(String yetki) {
    if (_aktifKullanici == null) return false;
    if (_aktifKullanici!.rolId == 'yonetici') return true;
    return false;
  }
}
