/// Parameter & helper bisnis murni untuk perhitungan Stock Opname (Pure Dart).
class SimpanOpnameParams {
  const SimpanOpnameParams({
    required this.idKloter,
    required this.lokasi,
    required this.tanggalOpname,
    required this.stokFisik,
    required this.terapkanKeStok,
    this.catatan,
  });

  final int idKloter;
  final String lokasi; // 'display' | 'gudang'
  final DateTime tanggalOpname;
  final int stokFisik;
  final bool terapkanKeStok;
  final String? catatan;

  /// Helper bisnis murni menghitung selisih (`stokFisik - stokSistem`).
  static int hitungSelisih({
    required int stokSistem,
    required int stokFisik,
  }) =>
      stokFisik - stokSistem;

  /// Helper bisnis murni menentukan status opname: `sesuai` | `kurang` | `lebih`.
  static String tentukanStatus({
    required int stokSistem,
    required int stokFisik,
  }) {
    final selisih = hitungSelisih(
      stokSistem: stokSistem,
      stokFisik: stokFisik,
    );
    if (selisih == 0) return 'sesuai';
    if (selisih < 0) return 'kurang';
    return 'lebih';
  }
}
