class PenguranganProduk {
  const PenguranganProduk({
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

  String get labelLengkap {
    final parts = <String>[
      if (brand.isNotEmpty) brand,
      if (varian.isNotEmpty) varian,
    ];
    return parts.isEmpty ? namaBarang : '$namaBarang (${parts.join(' • ')})';
  }
}
