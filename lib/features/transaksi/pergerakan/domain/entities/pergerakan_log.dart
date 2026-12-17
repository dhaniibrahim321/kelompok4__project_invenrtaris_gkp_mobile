class PergerakanLog {
  const PergerakanLog({
    required this.id,
    required this.idKloter,
    required this.namaKloter,
    required this.sku,
    required this.namaBarang,
    required this.satuan,
    required this.jumlahPindah,
    required this.tanggalPindah,
    this.letakRak,
    this.catatan,
    required this.namaPetugas,
    required this.createdAt,
  });

  final int id;
  final int idKloter;
  final String namaKloter;
  final String sku;
  final String namaBarang;
  final String satuan;
  final int jumlahPindah;
  final DateTime tanggalPindah;
  final String? letakRak;
  final String? catatan;
  final String namaPetugas;
  final DateTime createdAt;
}
