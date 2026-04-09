class Ayarlar {
  final String gunKapanisSaati; // örn. "05:00"
  final int sktUyariEsigi; // kaç gün kala uyarı verilsin
  final int siparisTahminGunSayisi; // varsayılan tahmin günü

  Ayarlar({
    required this.gunKapanisSaati,
    required this.sktUyariEsigi,
    required this.siparisTahminGunSayisi,
  });

  factory Ayarlar.fromMap(Map<String, dynamic> map) {
    return Ayarlar(
      gunKapanisSaati: map['gunKapanisSaati'] ?? '05:00',
      sktUyariEsigi: map['sktUyariEsigi'] ?? 2,
      siparisTahminGunSayisi: map['siparisTahminGunSayisi'] ?? 7,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'gunKapanisSaati': gunKapanisSaati,
      'sktUyariEsigi': sktUyariEsigi,
      'siparisTahminGunSayisi': siparisTahminGunSayisi,
    };
  }

  Ayarlar copyWith({
    String? gunKapanisSaati,
    int? sktUyariEsigi,
    int? siparisTahminGunSayisi,
  }) {
    return Ayarlar(
      gunKapanisSaati: gunKapanisSaati ?? this.gunKapanisSaati,
      sktUyariEsigi: sktUyariEsigi ?? this.sktUyariEsigi,
      siparisTahminGunSayisi:
          siparisTahminGunSayisi ?? this.siparisTahminGunSayisi,
    );
  }
}
