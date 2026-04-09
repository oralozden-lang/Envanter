class SktParti {
  final String id;
  final String subeId;
  final String urunId;
  final String urunAd;
  final double miktar;
  final DateTime sevkiyatTarihi;
  final DateTime sktTarihi;
  bool aktif;

  SktParti({
    required this.id,
    required this.subeId,
    required this.urunId,
    required this.urunAd,
    required this.miktar,
    required this.sevkiyatTarihi,
    required this.sktTarihi,
    required this.aktif,
  });

  int get kalanGun {
    final bugun = DateTime.now();
    final fark = sktTarihi.difference(
      DateTime(bugun.year, bugun.month, bugun.day),
    );
    return fark.inDays;
  }

  bool get sktGecti => kalanGun < 0;

  factory SktParti.fromMap(Map<String, dynamic> map, String id) {
    return SktParti(
      id: id,
      subeId: map['subeId'] ?? '',
      urunId: map['urunId'] ?? '',
      urunAd: map['urunAd'] ?? '',
      miktar: (map['miktar'] ?? 0).toDouble(),
      sevkiyatTarihi:
          (map['sevkiyatTarihi'] as dynamic)?.toDate() ?? DateTime.now(),
      sktTarihi: (map['sktTarihi'] as dynamic)?.toDate() ?? DateTime.now(),
      aktif: map['aktif'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'subeId': subeId,
      'urunId': urunId,
      'urunAd': urunAd,
      'miktar': miktar,
      'sevkiyatTarihi': sevkiyatTarihi,
      'sktTarihi': sktTarihi,
      'aktif': aktif,
    };
  }
}
