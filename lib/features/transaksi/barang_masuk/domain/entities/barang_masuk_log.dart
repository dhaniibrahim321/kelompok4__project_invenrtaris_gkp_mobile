class BarangMasukLog {
  BarangMasukLog({
    required this.id,
    required this.idKloter,
    required this.sku,
    required this.namaBarang,
    required this.satuan,
    required this.namaKloter,
    required this.jumlah,
    required this.tanggalMasuk,
    required this.namaPetugas,
    required this.createdAt,
    this.tanggalKedaluwarsa,
    this.lokasiRak,
    this.catatan,
  });

  final int id;
  final int idKloter;
  final String sku;
  final String namaBarang;
  final String satuan;
  final String namaKloter;
  final int jumlah;
  final DateTime tanggalMasuk;
  final DateTime? tanggalKedaluwarsa;
  final String? lokasiRak;
  final String? catatan;
  final String namaPetugas;
  final DateTime createdAt;
}
