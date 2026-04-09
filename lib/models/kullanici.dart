class Kullanici {
  final String id;
  final String ad;
  final String sifre;
  final String rolId;
  final List<String> subeIds;
  final bool aktif;

  Kullanici({
    required this.id,
    required this.ad,
    required this.sifre,
    required this.rolId,
    required this.subeIds,
    required this.aktif,
  });

  factory Kullanici.fromMap(Map<String, dynamic> map, String id) {
    return Kullanici(
      id: id,
      ad: map['ad'] ?? '',
      sifre: map['sifre'] ?? '',
      rolId: map['rolId'] ?? '',
      subeIds: List<String>.from(map['subeIds'] ?? []),
      aktif: map['aktif'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ad': ad,
      'sifre': sifre,
      'rolId': rolId,
      'subeIds': subeIds,
      'aktif': aktif,
    };
  }
}
