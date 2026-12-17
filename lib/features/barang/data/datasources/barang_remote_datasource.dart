import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/supabase_config.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/barang_params.dart';
import '../models/barang_model.dart';

abstract interface class BarangRemoteDataSource {
  Future<List<BarangModel>> getBarangList({String? query});

  Future<bool> isSkuExists(String sku, {int? excludeId});

  Future<BarangModel> createBarang(CreateBarangParams params);

  Future<BarangModel> updateBarang(UpdateBarangParams params);

  Future<void> softDeleteBarang(int id);

  Future<String> uploadFotoProduk({
    required Uint8List bytes,
    required String fileName,
  });
}

final class BarangRemoteDataSourceImpl implements BarangRemoteDataSource {
  BarangRemoteDataSourceImpl([this._client]);

  static const String _bucketName = 'produk-foto';

  final SupabaseClient? _client;

  SupabaseClient get _supabase => _client ?? SupabaseConfig.client;

  Never _rethrowMapped(Object e, String fallbackMessage) {
    if (e is AppException) throw e;
    if (e is StorageException) {
      throw ServerException(e.message, code: e.statusCode);
    }
    if (e is PostgrestException) {
      if (e.code == '23505') {
        throw ValidationException('SKU sudah terdaftar pada produk lain.');
      }
      throw ServerException(e.message, code: e.code);
    }
    final text = e.toString();
    if (text.contains('SocketException') ||
        text.contains('Failed host lookup')) {
      throw NetworkException();
    }
    throw ServerException('$fallbackMessage: $text');
  }

  String _contentTypeFromFileName(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  @override
  Future<List<BarangModel>> getBarangList({String? query}) async {
    try {
      var req = _supabase
          .from('barang')
          .select(
            'id, sku, nama_barang, brand, varian, kategori, satuan, stok_minimum, foto_url, is_deleted, created_at',
          )
          .eq('is_deleted', false);

      final keyword = query?.trim() ?? '';
      if (keyword.isNotEmpty) {
        final escaped = keyword.replaceAll(',', ' ');
        req = req.or(
          'nama_barang.ilike.%$escaped%,sku.ilike.%$escaped%,brand.ilike.%$escaped%,varian.ilike.%$escaped%,kategori.ilike.%$escaped%',
        );
      }

      final rows = await req.order('nama_barang', ascending: true);
      return (rows as List<dynamic>)
          .map((e) => BarangModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _rethrowMapped(e, 'Gagal memuat daftar master barang');
    }
  }

  @override
  Future<bool> isSkuExists(String sku, {int? excludeId}) async {
    try {
      final normalized = sku.trim();
      if (normalized.isEmpty) return false;

      var req = _supabase.from('barang').select('id').eq('sku', normalized);
      if (excludeId != null) {
        req = req.neq('id', excludeId);
      }
      final row = await req.maybeSingle();
      return row != null;
    } catch (e) {
      _rethrowMapped(e, 'Gagal memeriksa ketersediaan SKU');
    }
  }

  @override
  Future<BarangModel> createBarang(CreateBarangParams params) async {
    try {
      final payload = <String, dynamic>{
        'sku': params.sku.trim(),
        'nama_barang': params.namaBarang.trim(),
        'brand': params.brand.trim(),
        'varian': params.varian.trim(),
        'kategori': params.kategori.trim().isEmpty
            ? 'Umum'
            : params.kategori.trim(),
        'satuan': params.satuan.trim().isEmpty ? 'pcs' : params.satuan.trim(),
        'stok_minimum': params.stokMinimum,
        'foto_url': params.fotoUrl?.trim().isEmpty ?? true
            ? null
            : params.fotoUrl!.trim(),
      };

      final row = await _supabase
          .from('barang')
          .insert(payload)
          .select(
            'id, sku, nama_barang, brand, varian, kategori, satuan, stok_minimum, foto_url, is_deleted, created_at',
          )
          .single();

      return BarangModel.fromJson(row);
    } catch (e) {
      _rethrowMapped(e, 'Gagal menambah data barang');
    }
  }

  @override
  Future<BarangModel> updateBarang(UpdateBarangParams params) async {
    try {
      final payload = <String, dynamic>{
        'sku': params.sku.trim(),
        'nama_barang': params.namaBarang.trim(),
        'brand': params.brand.trim(),
        'varian': params.varian.trim(),
        'kategori': params.kategori.trim().isEmpty
            ? 'Umum'
            : params.kategori.trim(),
        'satuan': params.satuan.trim().isEmpty ? 'pcs' : params.satuan.trim(),
        'stok_minimum': params.stokMinimum,
        'foto_url': params.fotoUrl?.trim().isEmpty ?? true
            ? null
            : params.fotoUrl!.trim(),
      };

      final row = await _supabase
          .from('barang')
          .update(payload)
          .eq('id', params.id)
          .select(
            'id, sku, nama_barang, brand, varian, kategori, satuan, stok_minimum, foto_url, is_deleted, created_at',
          )
          .single();

      return BarangModel.fromJson(row);
    } catch (e) {
      _rethrowMapped(e, 'Gagal memperbarui data barang');
    }
  }

  @override
  Future<void> softDeleteBarang(int id) async {
    try {
      await _supabase
          .from('barang')
          .update({'is_deleted': true})
          .eq('id', id);
    } catch (e) {
      _rethrowMapped(e, 'Gagal menghapus data barang');
    }
  }

  @override
  Future<String> uploadFotoProduk({
    required Uint8List bytes,
    required String fileName,
  }) async {
    try {
      final sanitized = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
      final storagePath =
          'barang/${DateTime.now().millisecondsSinceEpoch}_$sanitized';
      await _supabase.storage.from(_bucketName).uploadBinary(
        storagePath,
        bytes,
        fileOptions: FileOptions(
          contentType: _contentTypeFromFileName(sanitized),
          upsert: true,
        ),
      );
      return _supabase.storage.from(_bucketName).getPublicUrl(storagePath);
    } catch (e) {
      _rethrowMapped(e, 'Gagal mengunggah foto produk');
    }
  }
}
