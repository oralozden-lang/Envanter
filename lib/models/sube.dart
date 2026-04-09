class Sube {
  final String id;
  final String ad;
  final bool aktif;

  Sube({required this.id, required this.ad, required this.aktif});

  factory Sube.fromMap(Map<String, dynamic> map, String id) {
    return Sube(id: id, ad: map['ad'] ?? '', aktif: map['aktif'] ?? true);
  }

  Map<String, dynamic> toMap() {
    return {'ad': ad, 'aktif': aktif};
  }
}
