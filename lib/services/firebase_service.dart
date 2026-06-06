import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/kullanici.dart';
import '../models/sube.dart';
import '../models/rol.dart';
import '../models/urun.dart';
import '../models/bolum.dart';
import '../models/skt.dart';
import '../models/ayarlar.dart';

class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── KULLANICI ───────────────────────────────────────────

  Future<Kullanici?> girisYap(String ad, String sifre) async {
    try {
      final query = await _db
          .collection('kullanicilar')
          .where('ad', isEqualTo: ad)
          .get();

      if (query.docs.isEmpty) return null;

      final doc = query.docs.first;
      final data = doc.data();

      if (data['sifre'] != sifre) return null;
      if (data['aktif'] != true) return null;

      return Kullanici.fromMap(data, doc.id);
    } catch (e) {
      debugPrint('Giriş hatası: $e');
      return null;
    }
  }

  Future<List<Kullanici>> kullanicilariGetir() async {
    final query = await _db.collection('kullanicilar').get();
    return query.docs.map((d) => Kullanici.fromMap(d.data(), d.id)).toList();
  }

  Future<void> kullaniciEkle(Kullanici kullanici) async {
    await _db.collection('kullanicilar').add(kullanici.toMap());
  }

  Future<void> kullaniciGuncelle(String id, Map<String, dynamic> data) async {
    await _db.collection('kullanicilar').doc(id).update(data);
  }

  Future<void> kullaniciSil(String id) async {
    await _db.collection('kullanicilar').doc(id).delete();
  }

  // ─── ŞUBE ────────────────────────────────────────────────

  Future<List<Sube>> subeleriGetir() async {
    final query = await _db.collection('subeler').get();
    return query.docs.map((d) => Sube.fromMap(d.data(), d.id)).toList();
  }

  Future<void> subeEkle(Sube sube) async {
    await _db.collection('subeler').add(sube.toMap());
  }

  Future<void> subeGuncelle(String id, Map<String, dynamic> data) async {
    await _db.collection('subeler').doc(id).update(data);
  }

  Future<void> subeSil(String id) async {
    await _db.collection('subeler').doc(id).delete();
  }

  // ─── ROL ─────────────────────────────────────────────────

  Future<List<Rol>> rolleriGetir() async {
    final query = await _db.collection('roller').get();
    return query.docs.map((d) => Rol.fromMap(d.data(), d.id)).toList();
  }

  Future<void> rolEkle(Rol rol) async {
    await _db.collection('roller').add(rol.toMap());
  }

  Future<void> rolGuncelle(String id, Map<String, dynamic> data) async {
    await _db.collection('roller').doc(id).update(data);
  }

  Future<void> rolSil(String id) async {
    await _db.collection('roller').doc(id).delete();
  }

  // ─── ÜRÜN ────────────────────────────────────────────────

  Future<List<Urun>> urunleriGetir() async {
    final query = await _db.collection('urunler').get();
    return query.docs.map((d) => Urun.fromMap(d.data(), d.id)).toList();
  }

  Future<void> urunEkle(Urun urun) async {
    await _db.collection('urunler').add(urun.toMap());
  }

  Future<void> urunGuncelle(String id, Map<String, dynamic> data) async {
    await _db.collection('urunler').doc(id).update(data);
  }

  Future<void> urunSil(String id) async {
    await _db.collection('urunler').doc(id).delete();
  }

  // ─── BÖLÜM ───────────────────────────────────────────────

  Future<List<Bolum>> bolumleriGetir(String subeId) async {
    final query = await _db
        .collection('subeler')
        .doc(subeId)
        .collection('bolumler')
        .orderBy('siraNo')
        .get();
    return query.docs.map((d) => Bolum.fromMap(d.data(), d.id)).toList();
  }

  Future<void> bolumEkle(String subeId, Bolum bolum) async {
    await _db
        .collection('subeler')
        .doc(subeId)
        .collection('bolumler')
        .add(bolum.toMap());
  }

  Future<void> bolumGuncelle(
    String subeId,
    String bolumId,
    Map<String, dynamic> data,
  ) async {
    await _db
        .collection('subeler')
        .doc(subeId)
        .collection('bolumler')
        .doc(bolumId)
        .update(data);
  }

  Future<void> bolumSil(String subeId, String bolumId) async {
    await _db
        .collection('subeler')
        .doc(subeId)
        .collection('bolumler')
        .doc(bolumId)
        .delete();
  }

  // ─── SAYIM ───────────────────────────────────────────────

  String _sayimTarihi(DateTime tarih) {
    return '${tarih.year}-${tarih.month.toString().padLeft(2, '0')}-${tarih.day.toString().padLeft(2, '0')}';
  }

  String guncelTarihiGetir(String kapanisSaati) {
    final simdi = DateTime.now();
    final parcalar = kapanisSaati.split(':');
    final kapanisSaat = int.tryParse(parcalar[0]) ?? 5;
    final kapanisDakika = int.tryParse(parcalar[1]) ?? 0;

    final kapanisZamani = DateTime(
      simdi.year,
      simdi.month,
      simdi.day,
      kapanisSaat,
      kapanisDakika,
    );

    if (simdi.isBefore(kapanisZamani)) {
      final dun = simdi.subtract(const Duration(days: 1));
      return _sayimTarihi(dun);
    }
    return _sayimTarihi(simdi);
  }

  Future<void> sayimKaydet({
    required String subeId,
    required String tarih,
    required String bolumId,
    required String bolumAd,
    required String kayitId,
    required String urunId,
    required String urunAd,
    required String sayimTipi,
    required double dara,
    required double paketAgirlik,
    required double kutuIciAdet,
    required double miktar,
    required double ekstraMiktar,
    required double toplam,
    required String kullaniciId,
  }) async {
    await _db
        .collection('sayimlar')
        .doc(subeId)
        .collection(tarih)
        .doc(kayitId)
        .set({
          'kayitId': kayitId,
          'bolumId': bolumId,
          'bolumAd': bolumAd,
          'urunId': urunId,
          'urunAd': urunAd,
          'sayimTipi': sayimTipi,
          'dara': dara,
          'paketAgirlik': paketAgirlik,
          'kutuIciAdet': kutuIciAdet,
          'miktar': miktar,
          'ekstraMiktar': ekstraMiktar,
          'toplam': toplam,
          'kullaniciId': kullaniciId,
          'zaman': FieldValue.serverTimestamp(),
        });
  }

  Future<List<Map<String, dynamic>>> sayimKayitlariniGetir(
    String subeId,
    String tarih,
    String bolumId,
  ) async {
    final query = await _db
        .collection('sayimlar')
        .doc(subeId)
        .collection(tarih)
        .where('bolumId', isEqualTo: bolumId)
        .get();
    return query.docs.map((d) => d.data()).toList();
  }

  Future<bool> gunKapaliMi(String subeId, String tarih) async {
    final doc = await _db
        .collection('sayimlar')
        .doc(subeId)
        .collection(tarih)
        .doc('_durum')
        .get();
    if (!doc.exists) return false;
    return doc.data()?['kapandi'] ?? false;
  }

  Future<void> gunuKapat(String subeId, String tarih) async {
    await _db
        .collection('sayimlar')
        .doc(subeId)
        .collection(tarih)
        .doc('_durum')
        .set({'kapandi': true, 'kapanmaZamani': FieldValue.serverTimestamp()});
  }

  Future<void> duzenlemeAc(String subeId, String tarih) async {
    await _db
        .collection('sayimlar')
        .doc(subeId)
        .collection(tarih)
        .doc('_durum')
        .set({
          'kapandi': false,
          'duzenlemeAcildi': true,
          'duzenlemeZamani': FieldValue.serverTimestamp(),
        });
  }

  // ─── SKT ─────────────────────────────────────────────────

  Future<List<SktParti>> sktPartileriGetir(String subeId) async {
    final query = await _db
        .collection('sktPartiler')
        .where('subeId', isEqualTo: subeId)
        .where('aktif', isEqualTo: true)
        .get();
    return query.docs.map((d) => SktParti.fromMap(d.data(), d.id)).toList();
  }

  Future<void> sktPartiEkle(SktParti parti) async {
    await _db.collection('sktPartiler').add(parti.toMap());
  }

  Future<void> sktPartiGuncelle(String id, Map<String, dynamic> data) async {
    await _db.collection('sktPartiler').doc(id).update(data);
  }

  // ─── AYARLAR ─────────────────────────────────────────────

  Future<Ayarlar> ayarlariGetir() async {
    final doc = await _db.collection('ayarlar').doc('genel').get();
    if (!doc.exists) {
      return Ayarlar(
        gunKapanisSaati: '05:00',
        sktUyariEsigi: 2,
        siparisTahminGunSayisi: 7,
      );
    }
    return Ayarlar.fromMap(doc.data()!);
  }

  Future<void> ayarlariGuncelle(Map<String, dynamic> data) async {
    await _db
        .collection('ayarlar')
        .doc('genel')
        .set(data, SetOptions(merge: true));
  }

  // ─── ÜRÜN SIRASI ─────────────────────────────────────────

  Future<List<String>> urunSirasiGetir(String subeId) async {
    final doc = await _db
        .collection('subeler')
        .doc(subeId)
        .collection('urunSirasi')
        .doc('liste')
        .get();
    if (!doc.exists) return [];
    return List<String>.from(doc.data()?['sira'] ?? []);
  }

  Future<void> urunSirasiKaydet(String subeId, List<String> sira) async {
    await _db
        .collection('subeler')
        .doc(subeId)
        .collection('urunSirasi')
        .doc('liste')
        .set({'sira': sira});
  }

  Future<void> sayimKayitGuncelle({
    required String subeId,
    required String tarih,
    required String bolumId,
    required String kayitId,
    required double yeniToplam,
  }) async {
    await _db
        .collection('sayimlar')
        .doc(subeId)
        .collection(tarih)
        .doc(kayitId)
        .update({'toplam': yeniToplam});
  }
}
