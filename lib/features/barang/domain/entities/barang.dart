class Barang {
  const Barang({
    required this.id,
    required this.sku,
    required this.namaBarang,
    required this.brand,
    required this.varian,
    required this.kategori,
    required this.satuan,
    required this.stokMinimum,
    this.fotoUrl,
    required this.isDeleted,
    required this.createdAt,
  });

  final int id;
  final String sku;
  final String namaBarang;
  final String brand;
  final String varian;
  final String kategori;
  final String satuan;
  final int stokMinimum;
  final String? fotoUrl;
  final bool isDeleted;
  final DateTime createdAt;

  String get subtitleRingkas {
    final parts = <String>[
      if (brand.isNotEmpty) brand,
      if (varian.isNotEmpty) varian,
    ];
    return parts.join(' • ');
  }
}
