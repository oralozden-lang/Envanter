import 'package:uuid/uuid.dart';

class BolumUrunu {
  final String kayitId; // benzersiz id - aynı ürün birden fazla eklenebilir
  final String urunId;
  final String urunAd;
  String sayimTipi; // 'tarti', 'paket', 'koli'
  double dara; // tartı için
  double paketAgirlik; // paket sayısı için (kg)
  double kutuIciAdet; // koli sayısı için
  int siraNo;

  BolumUrunu({
    required this.kayitId,
    required this.urunId,
    required this.urunAd,
    required this.sayimTipi,
    required this.dara,
    required this.paketAgirlik,
    required this.kutuIciAdet,
    required this.siraNo,
  });

  factory BolumUrunu.yeni({
    required String urunId,
    required String urunAd,
    required String sayimTipi,
    required double dara,
    required double paketAgirlik,
    required double kutuIciAdet,
    required int siraNo,
  }) {
    return BolumUrunu(
      kayitId: const Uuid().v4(),
      urunId: urunId,
      urunAd: urunAd,
      sayimTipi: sayimTipi,
      dara: dara,
      paketAgirlik: paketAgirlik,
      kutuIciAdet: kutuIciAdet,
      siraNo: siraNo,
    );
  }

  factory BolumUrunu.fromMap(Map<String, dynamic> map) {
    return BolumUrunu(
      kayitId: map['kayitId'] ?? const Uuid().v4(),
      urunId: map['urunId'] ?? '',
      urunAd: map['urunAd'] ?? '',
      sayimTipi: map['sayimTipi'] ?? 'tarti',
      dara: (map['dara'] ?? 0).toDouble(),
      paketAgirlik: (map['paketAgirlik'] ?? 0).toDouble(),
      kutuIciAdet: (map['kutuIciAdet'] ?? 1).toDouble(),
      siraNo: map['siraNo'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'kayitId': kayitId,
      'urunId': urunId,
      'urunAd': urunAd,
      'sayimTipi': sayimTipi,
      'dara': dara,
      'paketAgirlik': paketAgirlik,
      'kutuIciAdet': kutuIciAdet,
      'siraNo': siraNo,
    };
  }

  // Toplam hesaplama
  double toplamHesapla(double miktar, double ekstra) {
    switch (sayimTipi) {
      case 'tarti':
        final net = (miktar - dara) + ekstra;
        return net < 0 ? 0 : net;
      case 'paket':
        return (miktar * paketAgirlik) + ekstra;
      case 'koli':
        return (miktar * kutuIciAdet) + ekstra;
      default:
        return miktar + ekstra;
    }
  }

  String get birimAciklama {
    switch (sayimTipi) {
      case 'tarti':
        return 'Tartı | Dara: ${dara} kg';
      case 'paket':
        return 'Paket | ${paketAgirlik} kg/paket';
      case 'koli':
        return 'Koli | ${kutuIciAdet.toInt()} adet/koli';
      default:
        return '';
    }
  }

  String get sonucBirimi {
    switch (sayimTipi) {
      case 'tarti':
        return 'kg';
      case 'paket':
        return 'kg';
      case 'koli':
        return 'adet';
      default:
        return '';
    }
  }
}

class Bolum {
  final String id;
  String ad;
  int siraNo;
  List<BolumUrunu> urunler;

  Bolum({
    required this.id,
    required this.ad,
    required this.siraNo,
    required this.urunler,
  });

  factory Bolum.fromMap(Map<String, dynamic> map, String id) {
    return Bolum(
      id: id,
      ad: map['ad'] ?? '',
      siraNo: map['siraNo'] ?? 0,
      urunler: (map['urunler'] as List<dynamic>? ?? [])
          .map((u) => BolumUrunu.fromMap(u))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ad': ad,
      'siraNo': siraNo,
      'urunler': urunler.map((u) => u.toMap()).toList(),
    };
  }
}
