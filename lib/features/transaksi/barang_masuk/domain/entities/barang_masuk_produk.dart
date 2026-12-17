class BarangMasukProduk {
  BarangMasukProduk({
    required this.id,
    required this.sku,
    required this.namaBarang,
    required this.brand,
    required this.varian,
    required this.satuan,
  });

  final int id;
  final String sku;
  final String namaBarang;
  final String brand;
  final String varian;
  final String satuan;

  String get subtitle {
    final parts = <String>[
      sku,
      if (brand.isNotEmpty) brand,
      if (varian.isNotEmpty) varian,
    ];
    return parts.join(' • ');
  }
}
