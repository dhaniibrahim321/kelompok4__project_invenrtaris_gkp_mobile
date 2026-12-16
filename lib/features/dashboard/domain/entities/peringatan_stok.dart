/// Entitas produk dengan stok menipis atau habis (Pure Dart).
class PeringatanStok {
  const PeringatanStok({
    required this.idBarang,
    required this.sku,
    required this.namaBarang,
    required this.brand,
    required this.satuan,
    required this.stokMinimum,
    required this.totalGudang,
    required this.totalDisplay,
    required this.totalStok,
    required this.statusStok,
  });

  final int idBarang;
  final String sku;
  final String namaBarang;
  final String brand;
  final String satuan;
  final int stokMinimum;
  final int totalGudang;
  final int totalDisplay;
  final int totalStok;
  final String statusStok;
}
