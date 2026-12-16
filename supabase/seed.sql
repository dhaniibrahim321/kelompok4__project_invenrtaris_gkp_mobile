-- ============================================================================
-- SIGKP Mobile & Web — Seed Data Testing (Idempotent)
-- ============================================================================
-- Jalankan file ini SETELAH schema.sql dan views_and_rpc.sql.
-- Mencakup variasi kasus uji lengkap untuk semua fitur:
--   * Produk stok tersedia (multi-kloter untuk uji FEFO)
--   * Produk stok menipis (<= stok_minimum)
--   * Produk stok habis (0 pcs)
--   * Kloter mendekati kedaluwarsa (<= 30 hari)
--   * Kloter sudah kedaluwarsa (untuk uji pemblokiran pindah ke display)
-- ============================================================================

INSERT INTO public.barang (sku, nama_barang, brand, varian, kategori, satuan, stok_minimum, foto_url)
VALUES
  ('8997014400011', 'Hydrating Hyaluronic Acid Serum 30ml', 'Somethinc', '30ml', 'Skincare', 'pcs', 10, NULL),
  ('8997014400028', 'Gentle Low pH Facial Cleanser 100ml', 'Wardah', '100ml', 'Skincare', 'pcs', 10, NULL),
  ('8997014400035', 'UV Shield Aqua Fresh Sunscreen SPF 50', 'Wardah', '30ml', 'Skincare', 'pcs', 10, NULL),
  ('8997014400042', 'Velvet Matte Lip Cream', 'Make Over', '01 Crimson', 'Makeup', 'pcs', 10, NULL),
  ('8997014400059', 'Flawless Compact Powder', 'Luxcrime', 'Natural', 'Makeup', 'pcs', 10, NULL),
  ('8997014400066', 'Bloom Eau De Parfum 50ml', 'HMNS', 'Orgsm 50ml', 'Parfum', 'pcs', 5, NULL),
  ('8997014400073', 'Keratin Smooth Hair Vitamin Serum', 'Ellips', 'Pink 50ml', 'Haircare', 'pcs', 10, NULL),
  ('8997014400080', 'Niacinamide Brightening Body Lotion', 'Scarlett', 'Romansa 300ml', 'Bodycare', 'pcs', 10, NULL)
ON CONFLICT (sku) DO NOTHING;

-- Insert kloter hanya jika barang belum memiliki kloter sama sekali (idempotent)
DO $$
DECLARE
  v_id bigint;
BEGIN
  -- 1. Hydrating Serum: 2 kloter aktif (uji prioritas FEFO)
  SELECT id INTO v_id FROM public.barang WHERE sku = '8997014400011';
  IF v_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.kloter_stok WHERE id_barang = v_id) THEN
    INSERT INTO public.kloter_stok (id_barang, nama_kloter, tanggal_kedaluwarsa, lokasi_rak, jumlah_awal, stok_gudang, stok_display)
    VALUES
      (v_id, 'Kloter 1', CURRENT_DATE + 18,  'Rak A-01', 25, 10, 8),   -- Hampir ED (18 hari)
      (v_id, 'Kloter 2', CURRENT_DATE + 210, 'Rak A-02', 30, 24, 6);
  END IF;

  -- 2. Gentle Cleanser: stok aman
  SELECT id INTO v_id FROM public.barang WHERE sku = '8997014400028';
  IF v_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.kloter_stok WHERE id_barang = v_id) THEN
    INSERT INTO public.kloter_stok (id_barang, nama_kloter, tanggal_kedaluwarsa, lokasi_rak, jumlah_awal, stok_gudang, stok_display)
    VALUES
      (v_id, 'Kloter 1', CURRENT_DATE + 180, 'Rak A-03', 40, 22, 14);
  END IF;

  -- 3. UV Shield Sunscreen: 1 kloter kedaluwarsa (uji blokir display) + 1 kloter aman
  SELECT id INTO v_id FROM public.barang WHERE sku = '8997014400035';
  IF v_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.kloter_stok WHERE id_barang = v_id) THEN
    INSERT INTO public.kloter_stok (id_barang, nama_kloter, tanggal_kedaluwarsa, lokasi_rak, jumlah_awal, stok_gudang, stok_display)
    VALUES
      (v_id, 'Kloter 1', CURRENT_DATE - 5,   'Rak A-04', 10, 4, 0),    -- Sudah ED (uji blokir)
      (v_id, 'Kloter 2', CURRENT_DATE + 150, 'Rak A-04', 25, 15, 10);
  END IF;

  -- 4. Velvet Matte Lip Cream: stok menipis (<= 10 pcs)
  SELECT id INTO v_id FROM public.barang WHERE sku = '8997014400042';
  IF v_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.kloter_stok WHERE id_barang = v_id) THEN
    INSERT INTO public.kloter_stok (id_barang, nama_kloter, tanggal_kedaluwarsa, lokasi_rak, jumlah_awal, stok_gudang, stok_display)
    VALUES
      (v_id, 'Kloter 1', CURRENT_DATE + 90, 'Rak B-01', 20, 3, 4);     -- Total 7 pcs (menipis)
  END IF;

  -- 5. Flawless Compact Powder: stok habis (0 pcs)
  SELECT id INTO v_id FROM public.barang WHERE sku = '8997014400059';
  IF v_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.kloter_stok WHERE id_barang = v_id) THEN
    INSERT INTO public.kloter_stok (id_barang, nama_kloter, tanggal_kedaluwarsa, lokasi_rak, jumlah_awal, stok_gudang, stok_display)
    VALUES
      (v_id, 'Kloter 1', CURRENT_DATE + 120, 'Rak B-02', 15, 0, 0);    -- Total 0 pcs (habis)
  END IF;

  -- 6. Bloom Eau De Parfum: hampir ED (12 hari) + stok menipis
  SELECT id INTO v_id FROM public.barang WHERE sku = '8997014400066';
  IF v_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.kloter_stok WHERE id_barang = v_id) THEN
    INSERT INTO public.kloter_stok (id_barang, nama_kloter, tanggal_kedaluwarsa, lokasi_rak, jumlah_awal, stok_gudang, stok_display)
    VALUES
      (v_id, 'Kloter 1', CURRENT_DATE + 12, 'Rak C-01', 12, 2, 3);     -- Total 5 pcs & hampir ED
  END IF;

  -- 7. Keratin Smooth Hair Vitamin: stok aman
  SELECT id INTO v_id FROM public.barang WHERE sku = '8997014400073';
  IF v_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.kloter_stok WHERE id_barang = v_id) THEN
    INSERT INTO public.kloter_stok (id_barang, nama_kloter, tanggal_kedaluwarsa, lokasi_rak, jumlah_awal, stok_gudang, stok_display)
    VALUES
      (v_id, 'Kloter 1', CURRENT_DATE + 240, 'Rak D-01', 35, 20, 12);
  END IF;

  -- 8. Niacinamide Body Lotion: stok aman
  SELECT id INTO v_id FROM public.barang WHERE sku = '8997014400080';
  IF v_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.kloter_stok WHERE id_barang = v_id) THEN
    INSERT INTO public.kloter_stok (id_barang, nama_kloter, tanggal_kedaluwarsa, lokasi_rak, jumlah_awal, stok_gudang, stok_display)
    VALUES
      (v_id, 'Kloter 1', CURRENT_DATE + 200, 'Rak E-01', 30, 18, 9);
  END IF;
END $$;

-- ============================================================================
-- PANDUAN AKUN UJI (Jalankan SETELAH membuat 2 user di Authentication -> Users)
-- ============================================================================
-- 1. Buat user di Supabase Dashboard -> Authentication -> Users -> Add user:
--      a) Email: admin@sigkp.local | Password: password123 (Auto Confirm User: ON)
--      b) Email: staf@sigkp.local  | Password: password123 (Auto Confirm User: ON)
-- 2. Trigger handle_new_user otomatis mengisi tabel public.profiles.
-- 3. Jalankan perintah berikut sekali di SQL Editor untuk mengangkat role admin:
--
-- UPDATE public.profiles
-- SET role = 'admin', nama = 'Admin Gudang'
-- WHERE username = 'admin';
--
-- UPDATE public.profiles
-- SET nama = 'Staf Inventaris'
-- WHERE username = 'staf';
