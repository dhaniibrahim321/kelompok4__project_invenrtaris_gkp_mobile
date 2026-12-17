final class BarangMasukParams {
  BarangMasukParams({
    required this.idBarang,
    required this.jumlah,
    required this.tanggalMasuk,
    this.idKloter,
    this.namaKloter,
    this.tanggalKedaluwarsa,
    this.lokasiRak,
    this.catatan,
  });

  final int idBarang;
  final int jumlah;
  final DateTime tanggalMasuk;
  final int? idKloter;
  final String? namaKloter;
  final DateTime? tanggalKedaluwarsa;
  final String? lokasiRak;
  final String? catatan;

  bool get isNewKloter => idKloter == null;
}

final class BarangMasukResult {
  BarangMasukResult({
    required this.idLog,
    required this.idKloter,
    required this.namaKloter,
    required this.stokGudang,
    required this.stokDisplay,
  });

  final int idLog;
  final int idKloter;
  final String namaKloter;
  final int stokGudang;
  final int stokDisplay;
}
