/// Entitas kloter yang mendekati atau melewati tanggal kedaluwarsa (Pure Dart).
class PeringatanEd {
  const PeringatanEd({
    required this.idKloter,
    required this.idBarang,
    required this.sku,
    required this.namaBarang,
    required this.namaKloter,
    required this.tanggalKedaluwarsa,
    required this.stokGudang,
    required this.stokDisplay,
  });

  final int idKloter;
  final int idBarang;
  final String sku;
  final String namaBarang;
  final String namaKloter;
  final DateTime tanggalKedaluwarsa;
  final int stokGudang;
  final int stokDisplay;

  int get totalStok => stokGudang + stokDisplay;
}
