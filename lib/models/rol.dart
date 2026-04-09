class Rol {
  final String id;
  final String ad;
  final Map<String, bool> yetkiler;

  Rol({required this.id, required this.ad, required this.yetkiler});

  factory Rol.fromMap(Map<String, dynamic> map, String id) {
    return Rol(
      id: id,
      ad: map['ad'] ?? '',
      yetkiler: Map<String, bool>.from(map['yetkiler'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() {
    return {'ad': ad, 'yetkiler': yetkiler};
  }
}
