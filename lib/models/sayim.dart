class SayimKalemi {
  final String id;
  final String bolumId;
  final String bolumAd;
  final String urunId;
  final String urunAd;
  final String birimTipi;
  final double dara;
  final double kutuIciAdet;
  final double kutuIciAgirlik;
  double miktar;
  double ekstraMiktar;
  double eksilen;
  double toplam;
  final String kullaniciId;
  final DateTime zaman;

  SayimKalemi({
    required this.id,
    required this.bolumId,
    required this.bolumAd,
    required this.urunId,
    required this.urunAd,
    required this.birimTipi,
    required this.dara,
    required this.kutuIciAdet,
    required this.kutuIciAgirlik,
    required this.miktar,
    required this.ekstraMiktar,
    required this.eksilen,
    required this.toplam,
    required this.kullaniciId,
    required this.zaman,
  });

  factory SayimKalemi.fromMap(Map<String, dynamic> map, String id) {
    return SayimKalemi(
      id: id,
      bolumId: map['bolumId'] ?? '',
      bolumAd: map['bolumAd'] ?? '',
      urunId: map['urunId'] ?? '',
      urunAd: map['urunAd'] ?? '',
      birimTipi: map['birimTipi'] ?? 'adet',
      dara: (map['dara'] ?? 0).toDouble(),
      kutuIciAdet: (map['kutuIciAdet'] ?? 1).toDouble(),
      kutuIciAgirlik: (map['kutuIciAgirlik'] ?? 0).toDouble(),
      miktar: (map['miktar'] ?? 0).toDouble(),
      ekstraMiktar: (map['ekstraMiktar'] ?? 0).toDouble(),
      eksilen: (map['eksilen'] ?? 0).toDouble(),
      toplam: (map['toplam'] ?? 0).toDouble(),
      kullaniciId: map['kullaniciId'] ?? '',
      zaman: (map['zaman'] as dynamic)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bolumId': bolumId,
      'bolumAd': bolumAd,
      'urunId': urunId,
      'urunAd': urunAd,
      'birimTipi': birimTipi,
      'dara': dara,
      'kutuIciAdet': kutuIciAdet,
      'kutuIciAgirlik': kutuIciAgirlik,
      'miktar': miktar,
      'ekstraMiktar': ekstraMiktar,
      'eksilen': eksilen,
      'toplam': toplam,
      'kullaniciId': kullaniciId,
      'zaman': zaman,
    };
  }
}

class GunlukSayim {
  final String subeId;
  final String tarih;
  bool gunKapandi;
  bool duzenlemeAcik;
  final List<SayimKalemi> kalemler;

  GunlukSayim({
    required this.subeId,
    required this.tarih,
    required this.gunKapandi,
    required this.duzenlemeAcik,
    required this.kalemler,
  });
}
