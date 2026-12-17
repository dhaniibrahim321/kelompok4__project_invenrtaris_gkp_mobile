class StokProduk {
  const StokProduk({
    required this.idBarang,
    required this.sku,
    required this.namaBarang,
    required this.brand,
    required this.varian,
    required this.kategori,
    required this.satuan,
    required this.stokMinimum,
    this.fotoUrl,
    required this.totalGudang,
    required this.totalDisplay,
    required this.totalStok,
    required this.jumlahKloterAktif,
    this.edTerdekat,
    required this.statusStok,
  });

  final int idBarang;
  final String sku;
  final String namaBarang;
  final String brand;
  final String varian;
  final String kategori;
  final String satuan;
  final int stokMinimum;
  final String? fotoUrl;
  final int totalGudang;
  final int totalDisplay;
  final int totalStok;
  final int jumlahKloterAktif;
  final DateTime? edTerdekat;
  final String statusStok;

  String get subtitleRingkas {
    final parts = <String>[
      if (brand.isNotEmpty) brand,
      if (varian.isNotEmpty) varian,
    ];
    return parts.join(' • ');
  }
}
