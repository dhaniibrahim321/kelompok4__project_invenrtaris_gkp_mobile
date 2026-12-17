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

DO $$
DECLARE
  v_id bigint;
BEGIN
  SELECT id INTO v_id FROM public.barang WHERE sku = '8997014400011';
  IF v_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.kloter_stok WHERE id_barang = v_id) THEN
    INSERT INTO public.kloter_stok (id_barang, nama_kloter, tanggal_kedaluwarsa, lokasi_rak, jumlah_awal, stok_gudang, stok_display)
    VALUES
      (v_id, 'Kloter 1', CURRENT_DATE + 18,  'Rak A-01', 25, 10, 8),
      (v_id, 'Kloter 2', CURRENT_DATE + 210, 'Rak A-02', 30, 24, 6);
  END IF;

  SELECT id INTO v_id FROM public.barang WHERE sku = '8997014400028';
  IF v_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.kloter_stok WHERE id_barang = v_id) THEN
    INSERT INTO public.kloter_stok (id_barang, nama_kloter, tanggal_kedaluwarsa, lokasi_rak, jumlah_awal, stok_gudang, stok_display)
    VALUES
      (v_id, 'Kloter 1', CURRENT_DATE + 180, 'Rak A-03', 40, 22, 14);
  END IF;

  SELECT id INTO v_id FROM public.barang WHERE sku = '8997014400035';
  IF v_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.kloter_stok WHERE id_barang = v_id) THEN
    INSERT INTO public.kloter_stok (id_barang, nama_kloter, tanggal_kedaluwarsa, lokasi_rak, jumlah_awal, stok_gudang, stok_display)
    VALUES
      (v_id, 'Kloter 1', CURRENT_DATE - 5,   'Rak A-04', 10, 4, 0),
      (v_id, 'Kloter 2', CURRENT_DATE + 150, 'Rak A-04', 25, 15, 10);
  END IF;

  SELECT id INTO v_id FROM public.barang WHERE sku = '8997014400042';
  IF v_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.kloter_stok WHERE id_barang = v_id) THEN
    INSERT INTO public.kloter_stok (id_barang, nama_kloter, tanggal_kedaluwarsa, lokasi_rak, jumlah_awal, stok_gudang, stok_display)
    VALUES
      (v_id, 'Kloter 1', CURRENT_DATE + 90, 'Rak B-01', 20, 3, 4);
  END IF;

  SELECT id INTO v_id FROM public.barang WHERE sku = '8997014400059';
  IF v_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.kloter_stok WHERE id_barang = v_id) THEN
    INSERT INTO public.kloter_stok (id_barang, nama_kloter, tanggal_kedaluwarsa, lokasi_rak, jumlah_awal, stok_gudang, stok_display)
    VALUES
      (v_id, 'Kloter 1', CURRENT_DATE + 120, 'Rak B-02', 15, 0, 0);
  END IF;

  SELECT id INTO v_id FROM public.barang WHERE sku = '8997014400066';
  IF v_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.kloter_stok WHERE id_barang = v_id) THEN
    INSERT INTO public.kloter_stok (id_barang, nama_kloter, tanggal_kedaluwarsa, lokasi_rak, jumlah_awal, stok_gudang, stok_display)
    VALUES
      (v_id, 'Kloter 1', CURRENT_DATE + 12, 'Rak C-01', 12, 2, 3);
  END IF;

  SELECT id INTO v_id FROM public.barang WHERE sku = '8997014400073';
  IF v_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.kloter_stok WHERE id_barang = v_id) THEN
    INSERT INTO public.kloter_stok (id_barang, nama_kloter, tanggal_kedaluwarsa, lokasi_rak, jumlah_awal, stok_gudang, stok_display)
    VALUES
      (v_id, 'Kloter 1', CURRENT_DATE + 240, 'Rak D-01', 35, 20, 12);
  END IF;

  SELECT id INTO v_id FROM public.barang WHERE sku = '8997014400080';
  IF v_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.kloter_stok WHERE id_barang = v_id) THEN
    INSERT INTO public.kloter_stok (id_barang, nama_kloter, tanggal_kedaluwarsa, lokasi_rak, jumlah_awal, stok_gudang, stok_display)
    VALUES
      (v_id, 'Kloter 1', CURRENT_DATE + 200, 'Rak E-01', 30, 18, 9);
  END IF;
END $$;
