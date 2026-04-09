class Urun {
  final String id;
  final String ad;
  final int sktGunSayisi;
  final bool aktif;

  Urun({
    required this.id,
    required this.ad,
    required this.sktGunSayisi,
    required this.aktif,
  });

  factory Urun.fromMap(Map<String, dynamic> map, String id) {
    return Urun(
      id: id,
      ad: map['ad'] ?? '',
      sktGunSayisi: map['sktGunSayisi'] ?? 0,
      aktif: map['aktif'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {'ad': ad, 'sktGunSayisi': sktGunSayisi, 'aktif': aktif};
  }
}
