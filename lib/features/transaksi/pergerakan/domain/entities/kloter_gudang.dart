class KloterGudang {
  const KloterGudang({
    required this.id,
    required this.idBarang,
    required this.namaKloter,
    required this.tanggalKedaluwarsa,
    this.lokasiRak,
    required this.stokGudang,
    required this.stokDisplay,
  });

  final int id;
  final int idBarang;
  final String namaKloter;
  final DateTime tanggalKedaluwarsa;
  final String? lokasiRak;
  final int stokGudang;
  final int stokDisplay;

  int sisaHariDari(DateTime referenceDate) {
    final today = DateTime(
      referenceDate.year,
      referenceDate.month,
      referenceDate.day,
    );
    final exp = DateTime(
      tanggalKedaluwarsa.year,
      tanggalKedaluwarsa.month,
      tanggalKedaluwarsa.day,
    );
    return exp.difference(today).inDays;
  }

  bool isExpiredAt(DateTime referenceDate) => sisaHariDari(referenceDate) <= 0;

  bool get isExpired => isExpiredAt(DateTime.now());

  bool get isNearExpired {
    final sisa = sisaHariDari(DateTime.now());
    return sisa > 0 && sisa <= 30;
  }

  bool get dapatDipindahkan => !isExpired && stokGudang > 0;
}
