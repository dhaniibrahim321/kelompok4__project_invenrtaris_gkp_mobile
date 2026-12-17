class BarangMasukKloter {
  BarangMasukKloter({
    required this.id,
    required this.idBarang,
    required this.namaKloter,
    required this.tanggalKedaluwarsa,
    required this.stokGudang,
    required this.stokDisplay,
    this.lokasiRak,
  });

  final int id;
  final int idBarang;
  final String namaKloter;
  final DateTime tanggalKedaluwarsa;
  final int stokGudang;
  final int stokDisplay;
  final String? lokasiRak;

  bool get isExpired {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final exp = DateTime(
      tanggalKedaluwarsa.year,
      tanggalKedaluwarsa.month,
      tanggalKedaluwarsa.day,
    );
    return !exp.isAfter(today);
  }
}
