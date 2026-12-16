/// Entitas produk hasil pemindaian barcode SKU (Pure Dart).
class ScannedProduct {
  const ScannedProduct({
    required this.id,
    required this.sku,
    required this.namaBarang,
    required this.brand,
    required this.varian,
    this.fotoUrl,
  });

  final int id;
  final String sku;
  final String namaBarang;
  final String brand;
  final String varian;
  final String? fotoUrl;

  String get displayName {
    final parts = <String>[
      if (brand.trim().isNotEmpty) brand.trim(),
      namaBarang.trim(),
      if (varian.trim().isNotEmpty) '(${varian.trim()})',
    ];
    return parts.join(' ');
  }
}
