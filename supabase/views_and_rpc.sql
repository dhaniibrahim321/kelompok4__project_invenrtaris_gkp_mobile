-- ============================================================================
-- SIGKP Mobile & Web — Views & PostgreSQL RPC Functions Atomik (Supabase)
-- ============================================================================
-- Jalankan file ini SETELAH supabase/schema.sql.
-- Berisi:
--   - 2 View (security_invoker = true):
--       1. v_stok_produk
--       2. v_aktivitas_terbaru
--   - 5 Fungsi RPC Atomik (FOR UPDATE + validasi auth.uid()):
--       1. rpc_dashboard_ringkasan
--       2. rpc_barang_masuk
--       3. rpc_pindah_gudang_ke_display
--       4. rpc_kurangi_stok
--       5. rpc_simpan_opname
-- ============================================================================

-- ============================================================================
-- VIEW 1: v_stok_produk
-- Ringkasan stok per master barang (agregasi seluruh kloter aktif + ED terdekat)
-- ============================================================================
CREATE OR REPLACE VIEW public.v_stok_produk
WITH (security_invoker = true) AS
SELECT
  b.id                                                               AS id_barang,
  b.sku,
  b.nama_barang,
  b.brand,
  b.varian,
  b.kategori,
  b.satuan,
  b.stok_minimum,
  b.foto_url,
  COALESCE(SUM(k.stok_gudang), 0)::integer                           AS total_gudang,
  COALESCE(SUM(k.stok_display), 0)::integer                          AS total_display,
  COALESCE(SUM(k.stok_gudang + k.stok_display), 0)::integer          AS total_stok,
  COUNT(k.id) FILTER (WHERE (k.stok_gudang + k.stok_display) > 0)::integer
                                                                     AS jumlah_kloter_aktif,
  MIN(k.tanggal_kedaluwarsa) FILTER (WHERE (k.stok_gudang + k.stok_display) > 0)
                                                                     AS ed_terdekat,
  CASE
    WHEN COALESCE(SUM(k.stok_gudang + k.stok_display), 0) = 0        THEN 'habis'
    WHEN COALESCE(SUM(k.stok_gudang + k.stok_display), 0) <= b.stok_minimum
                                                                     THEN 'menipis'
    ELSE 'tersedia'
  END                                                                AS status_stok
FROM public.barang b
LEFT JOIN public.kloter_stok k
  ON k.id_barang = b.id
  AND k.is_deleted = false
WHERE b.is_deleted = false
GROUP BY
  b.id, b.sku, b.nama_barang, b.brand, b.varian,
  b.kategori, b.satuan, b.stok_minimum, b.foto_url;

-- ============================================================================
-- VIEW 2: v_aktivitas_terbaru
-- Gabungan UNION ALL seluruh aktivitas dari 4 tabel log (urut terbaru di atas)
-- ============================================================================
CREATE OR REPLACE VIEW public.v_aktivitas_terbaru
WITH (security_invoker = true) AS
SELECT
  'masuk:' || lm.id::text AS id_log,
  'masuk'::text           AS jenis,
  b.id                    AS id_barang,
  b.sku,
  b.nama_barang,
  k.id                    AS id_kloter,
  k.nama_kloter,
  lm.jumlah               AS jumlah,
  'gudang'::text          AS lokasi,
  NULL::text              AS status,
  lm.tanggal_masuk        AS tanggal,
  lm.catatan,
  lm.user_id,
  p.nama                  AS nama_petugas,
  lm.created_at
FROM public.log_barang_masuk lm
JOIN public.kloter_stok k ON k.id = lm.id_kloter
JOIN public.barang b      ON b.id = k.id_barang
JOIN public.profiles p    ON p.id = lm.user_id

UNION ALL

SELECT
  'pergerakan:' || lp.id::text AS id_log,
  'pergerakan'::text           AS jenis,
  b.id                         AS id_barang,
  b.sku,
  b.nama_barang,
  k.id                         AS id_kloter,
  k.nama_kloter,
  lp.jumlah_pindah             AS jumlah,
  'gudang -> display'::text    AS lokasi,
  NULL::text                   AS status,
  lp.tanggal_pindah            AS tanggal,
  lp.catatan,
  lp.user_id,
  p.nama                       AS nama_petugas,
  lp.created_at
FROM public.log_pergerakan lp
JOIN public.kloter_stok k ON k.id = lp.id_kloter
JOIN public.barang b      ON b.id = k.id_barang
JOIN public.profiles p    ON p.id = lp.user_id

UNION ALL

SELECT
  'pengurangan:' || lk.id::text AS id_log,
  lk.alasan                     AS jenis,   -- 'terjual' atau 'return'
  b.id                          AS id_barang,
  b.sku,
  b.nama_barang,
  k.id                          AS id_kloter,
  k.nama_kloter,
  lk.jumlah                     AS jumlah,
  lk.lokasi                     AS lokasi,  -- 'display' atau 'gudang'
  NULL::text                    AS status,
  lk.tanggal                    AS tanggal,
  lk.catatan,
  lk.user_id,
  p.nama                        AS nama_petugas,
  lk.created_at
FROM public.log_pengurangan lk
JOIN public.kloter_stok k ON k.id = lk.id_kloter
JOIN public.barang b      ON b.id = k.id_barang
JOIN public.profiles p    ON p.id = lk.user_id

UNION ALL

SELECT
  'opname:' || so.id::text AS id_log,
  'opname'::text           AS jenis,
  b.id                     AS id_barang,
  b.sku,
  b.nama_barang,
  k.id                     AS id_kloter,
  k.nama_kloter,
  so.selisih               AS jumlah,
  so.lokasi                AS lokasi,
  so.status                AS status,       -- 'sesuai' | 'kurang' | 'lebih'
  so.tanggal_opname        AS tanggal,
  so.catatan,
  so.user_id,
  p.nama                   AS nama_petugas,
  so.created_at
FROM public.stok_opname so
JOIN public.kloter_stok k ON k.id = so.id_kloter
JOIN public.barang b      ON b.id = k.id_barang
JOIN public.profiles p    ON p.id = so.user_id;

-- ============================================================================
-- RPC 1: rpc_dashboard_ringkasan
-- Mengembalikan metrik KPI ringkasan untuk halaman Dashboard
-- ============================================================================
CREATE OR REPLACE FUNCTION public.rpc_dashboard_ringkasan(
  p_batas_kritis integer DEFAULT NULL,
  p_hari_ed      integer DEFAULT 30
)
RETURNS jsonb
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id           uuid := auth.uid();
  v_batas_kritis      integer := CASE
    WHEN p_batas_kritis IS NULL THEN NULL
    ELSE GREATEST(p_batas_kritis, 0)
  END;
  v_hari_ed           integer := GREATEST(COALESCE(p_hari_ed, 30), 0);
  v_total_produk      integer;
  v_total_gudang      integer;
  v_total_display     integer;
  v_jumlah_menipis    integer;
  v_jumlah_habis      integer;
  v_jumlah_hampir_ed  integer;
  v_jumlah_kedaluwarsa integer;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Unauthorized: silakan login terlebih dahulu.';
  END IF;

  SELECT
    COUNT(*)::integer,
    COALESCE(SUM(total_gudang), 0)::integer,
    COALESCE(SUM(total_display), 0)::integer,
    COUNT(*) FILTER (
      WHERE total_stok > 0
        AND total_stok <= COALESCE(v_batas_kritis, stok_minimum)
    )::integer,
    COUNT(*) FILTER (WHERE total_stok = 0)::integer
  INTO
    v_total_produk,
    v_total_gudang,
    v_total_display,
    v_jumlah_menipis,
    v_jumlah_habis
  FROM (
    SELECT
      b.id,
      b.stok_minimum,
      COALESCE(SUM(k.stok_gudang), 0)  AS total_gudang,
      COALESCE(SUM(k.stok_display), 0) AS total_display,
      COALESCE(SUM(k.stok_gudang + k.stok_display), 0) AS total_stok
    FROM public.barang b
    LEFT JOIN public.kloter_stok k
      ON k.id_barang = b.id AND k.is_deleted = false
    WHERE b.is_deleted = false
    GROUP BY b.id, b.stok_minimum
  ) s;

  SELECT
    COUNT(*) FILTER (
      WHERE k.tanggal_kedaluwarsa > CURRENT_DATE
        AND k.tanggal_kedaluwarsa <= (CURRENT_DATE + v_hari_ed)
    )::integer,
    COUNT(*) FILTER (
      WHERE k.tanggal_kedaluwarsa <= CURRENT_DATE
    )::integer
  INTO
    v_jumlah_hampir_ed,
    v_jumlah_kedaluwarsa
  FROM public.kloter_stok k
  JOIN public.barang b ON b.id = k.id_barang
  WHERE k.is_deleted = false
    AND b.is_deleted = false
    AND (k.stok_gudang + k.stok_display) > 0;

  RETURN jsonb_build_object(
    'total_produk',        v_total_produk,
    'total_stok_gudang',   v_total_gudang,
    'total_stok_display',  v_total_display,
    'total_stok',          v_total_gudang + v_total_display,
    'jumlah_menipis',      v_jumlah_menipis,
    'jumlah_habis',        v_jumlah_habis,
    'jumlah_hampir_ed',    v_jumlah_hampir_ed,
    'jumlah_kedaluwarsa',  v_jumlah_kedaluwarsa
  );
END;
$$;

-- ============================================================================
-- RPC 2: rpc_barang_masuk
-- Atomik: buat kloter baru ATAU tambah stok ke kloter existing + log_barang_masuk
-- ============================================================================
CREATE OR REPLACE FUNCTION public.rpc_barang_masuk(
  p_id_barang           bigint,
  p_jumlah              integer,
  p_tanggal_masuk       date    DEFAULT CURRENT_DATE,
  p_id_kloter           bigint  DEFAULT NULL,
  p_nama_kloter         text    DEFAULT NULL,
  p_tanggal_kedaluwarsa date    DEFAULT NULL,
  p_lokasi_rak          text    DEFAULT NULL,
  p_catatan             text    DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id      uuid := auth.uid();
  v_tgl_masuk    date := COALESCE(p_tanggal_masuk, CURRENT_DATE);
  v_kloter       public.kloter_stok%ROWTYPE;
  v_next_nomor   integer;
  v_nama_kloter  text;
  v_log_id       bigint;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Unauthorized: silakan login terlebih dahulu.';
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.profiles WHERE id = v_user_id) THEN
    RAISE EXCEPTION 'Profil pengguna tidak ditemukan.';
  END IF;

  IF p_jumlah IS NULL OR p_jumlah <= 0 THEN
    RAISE EXCEPTION 'Jumlah barang masuk harus lebih dari 0.';
  END IF;

  IF v_tgl_masuk > CURRENT_DATE THEN
    RAISE EXCEPTION 'Tanggal masuk tidak boleh melebihi hari ini.';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM public.barang WHERE id = p_id_barang AND is_deleted = false
  ) THEN
    RAISE EXCEPTION 'Barang tidak ditemukan atau sudah dihapus.';
  END IF;

  IF p_id_kloter IS NULL THEN
    -- Mode 1: Kloter Baru
    IF p_tanggal_kedaluwarsa IS NULL THEN
      RAISE EXCEPTION 'Tanggal kedaluwarsa wajib diisi untuk kloter baru.';
    END IF;

    IF p_tanggal_kedaluwarsa <= v_tgl_masuk THEN
      RAISE EXCEPTION 'Tanggal kedaluwarsa harus setelah tanggal masuk.';
    END IF;

    IF p_tanggal_kedaluwarsa <= CURRENT_DATE THEN
      RAISE EXCEPTION 'Barang yang sudah kedaluwarsa tidak boleh dimasukkan sebagai kloter baru.';
    END IF;

    v_nama_kloter := NULLIF(btrim(COALESCE(p_nama_kloter, '')), '');
    IF v_nama_kloter IS NULL THEN
      SELECT COUNT(*)::integer + 1
      INTO v_next_nomor
      FROM public.kloter_stok
      WHERE id_barang = p_id_barang;

      v_nama_kloter := 'Kloter ' || v_next_nomor;
    END IF;

    INSERT INTO public.kloter_stok (
      id_barang,
      nama_kloter,
      tanggal_kedaluwarsa,
      lokasi_rak,
      jumlah_awal,
      stok_gudang,
      stok_display
    )
    VALUES (
      p_id_barang,
      v_nama_kloter,
      p_tanggal_kedaluwarsa,
      NULLIF(btrim(COALESCE(p_lokasi_rak, '')), ''),
      p_jumlah,
      p_jumlah,
      0
    )
    RETURNING * INTO v_kloter;
  ELSE
    -- Mode 2: Tambah ke Kloter Existing (row-level lock FOR UPDATE)
    SELECT *
    INTO v_kloter
    FROM public.kloter_stok
    WHERE id = p_id_kloter
      AND id_barang = p_id_barang
      AND is_deleted = false
    FOR UPDATE;

    IF NOT FOUND THEN
      RAISE EXCEPTION 'Kloter tujuan tidak ditemukan untuk barang tersebut.';
    END IF;

    IF v_kloter.tanggal_kedaluwarsa <= CURRENT_DATE THEN
      RAISE EXCEPTION 'Tidak dapat menambah stok ke kloter yang sudah kedaluwarsa.';
    END IF;

    UPDATE public.kloter_stok
    SET
      stok_gudang = stok_gudang + p_jumlah,
      jumlah_awal = jumlah_awal + p_jumlah,
      lokasi_rak  = COALESCE(NULLIF(btrim(COALESCE(p_lokasi_rak, '')), ''), lokasi_rak)
    WHERE id = v_kloter.id
    RETURNING * INTO v_kloter;
  END IF;

  INSERT INTO public.log_barang_masuk (
    id_kloter,
    jumlah,
    tanggal_masuk,
    lokasi_rak,
    catatan,
    user_id
  )
  VALUES (
    v_kloter.id,
    p_jumlah,
    v_tgl_masuk,
    COALESCE(NULLIF(btrim(COALESCE(p_lokasi_rak, '')), ''), v_kloter.lokasi_rak),
    NULLIF(btrim(COALESCE(p_catatan, '')), ''),
    v_user_id
  )
  RETURNING id INTO v_log_id;

  RETURN jsonb_build_object(
    'id_log',              v_log_id,
    'id_kloter',           v_kloter.id,
    'nama_kloter',         v_kloter.nama_kloter,
    'tanggal_kedaluwarsa', v_kloter.tanggal_kedaluwarsa,
    'stok_gudang',         v_kloter.stok_gudang,
    'stok_display',        v_kloter.stok_display
  );
END;
$$;

-- ============================================================================
-- RPC 3: rpc_pindah_gudang_ke_display
-- Atomik: validasi FEFO/ED & stok gudang, pindah gudang -> display + log_pergerakan
-- ============================================================================
CREATE OR REPLACE FUNCTION public.rpc_pindah_gudang_ke_display(
  p_id_kloter      bigint,
  p_jumlah_pindah  integer,
  p_tanggal_pindah date DEFAULT CURRENT_DATE,
  p_letak_rak      text DEFAULT NULL,
  p_catatan        text DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id    uuid := auth.uid();
  v_tgl_pindah date := COALESCE(p_tanggal_pindah, CURRENT_DATE);
  v_kloter     public.kloter_stok%ROWTYPE;
  v_log_id     bigint;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Unauthorized: silakan login terlebih dahulu.';
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.profiles WHERE id = v_user_id) THEN
    RAISE EXCEPTION 'Profil pengguna tidak ditemukan.';
  END IF;

  IF p_jumlah_pindah IS NULL OR p_jumlah_pindah <= 0 THEN
    RAISE EXCEPTION 'Jumlah perpindahan harus lebih dari 0.';
  END IF;

  IF v_tgl_pindah > CURRENT_DATE THEN
    RAISE EXCEPTION 'Tanggal perpindahan tidak boleh melebihi hari ini.';
  END IF;

  SELECT k.*
  INTO v_kloter
  FROM public.kloter_stok k
  JOIN public.barang b ON b.id = k.id_barang
  WHERE k.id = p_id_kloter
    AND k.is_deleted = false
    AND b.is_deleted = false
  FOR UPDATE OF k;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Kloter stok tidak ditemukan.';
  END IF;

  IF v_kloter.tanggal_kedaluwarsa <= CURRENT_DATE THEN
    RAISE EXCEPTION 'Kloter sudah kedaluwarsa dan tidak boleh dipindahkan ke display.';
  END IF;

  IF p_jumlah_pindah > v_kloter.stok_gudang THEN
    RAISE EXCEPTION 'Stok gudang tidak mencukupi (tersedia: % pcs).', v_kloter.stok_gudang;
  END IF;

  UPDATE public.kloter_stok
  SET
    stok_gudang  = stok_gudang - p_jumlah_pindah,
    stok_display = stok_display + p_jumlah_pindah
  WHERE id = v_kloter.id
  RETURNING * INTO v_kloter;

  INSERT INTO public.log_pergerakan (
    id_kloter,
    jumlah_pindah,
    tanggal_pindah,
    letak_rak,
    catatan,
    user_id
  )
  VALUES (
    v_kloter.id,
    p_jumlah_pindah,
    v_tgl_pindah,
    NULLIF(btrim(COALESCE(p_letak_rak, '')), ''),
    NULLIF(btrim(COALESCE(p_catatan, '')), ''),
    v_user_id
  )
  RETURNING id INTO v_log_id;

  RETURN jsonb_build_object(
    'id_log',       v_log_id,
    'id_kloter',    v_kloter.id,
    'stok_gudang',  v_kloter.stok_gudang,
    'stok_display', v_kloter.stok_display
  );
END;
$$;

-- ============================================================================
-- RPC 4: rpc_kurangi_stok
-- Atomik: pengurangan gabungan ('terjual' | 'return') dari 'display' | 'gudang'
-- ============================================================================
CREATE OR REPLACE FUNCTION public.rpc_kurangi_stok(
  p_id_kloter bigint,
  p_alasan    text,
  p_lokasi    text    DEFAULT 'display',
  p_jumlah    integer DEFAULT 1,
  p_tanggal   date    DEFAULT CURRENT_DATE,
  p_catatan   text    DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_alasan  text := lower(btrim(COALESCE(p_alasan, '')));
  v_lokasi  text := lower(btrim(COALESCE(p_lokasi, 'display')));
  v_tanggal date := COALESCE(p_tanggal, CURRENT_DATE);
  v_kloter  public.kloter_stok%ROWTYPE;
  v_log_id  bigint;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Unauthorized: silakan login terlebih dahulu.';
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.profiles WHERE id = v_user_id) THEN
    RAISE EXCEPTION 'Profil pengguna tidak ditemukan.';
  END IF;

  IF v_alasan NOT IN ('terjual', 'return') THEN
    RAISE EXCEPTION 'Alasan pengurangan harus terjual atau return.';
  END IF;

  IF v_lokasi NOT IN ('display', 'gudang') THEN
    RAISE EXCEPTION 'Lokasi pengurangan harus display atau gudang.';
  END IF;

  IF p_jumlah IS NULL OR p_jumlah <= 0 THEN
    RAISE EXCEPTION 'Jumlah pengurangan harus lebih dari 0.';
  END IF;

  IF v_tanggal > CURRENT_DATE THEN
    RAISE EXCEPTION 'Tanggal pengurangan tidak boleh melebihi hari ini.';
  END IF;

  SELECT k.*
  INTO v_kloter
  FROM public.kloter_stok k
  JOIN public.barang b ON b.id = k.id_barang
  WHERE k.id = p_id_kloter
    AND k.is_deleted = false
    AND b.is_deleted = false
  FOR UPDATE OF k;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Kloter stok tidak ditemukan.';
  END IF;

  IF v_lokasi = 'display' THEN
    IF p_jumlah > v_kloter.stok_display THEN
      RAISE EXCEPTION 'Stok display tidak mencukupi (tersedia: % pcs).', v_kloter.stok_display;
    END IF;

    UPDATE public.kloter_stok
    SET stok_display = stok_display - p_jumlah
    WHERE id = v_kloter.id
    RETURNING * INTO v_kloter;
  ELSE
    IF p_jumlah > v_kloter.stok_gudang THEN
      RAISE EXCEPTION 'Stok gudang tidak mencukupi (tersedia: % pcs).', v_kloter.stok_gudang;
    END IF;

    UPDATE public.kloter_stok
    SET stok_gudang = stok_gudang - p_jumlah
    WHERE id = v_kloter.id
    RETURNING * INTO v_kloter;
  END IF;

  INSERT INTO public.log_pengurangan (
    id_kloter,
    alasan,
    lokasi,
    jumlah,
    tanggal,
    catatan,
    user_id
  )
  VALUES (
    v_kloter.id,
    v_alasan,
    v_lokasi,
    p_jumlah,
    v_tanggal,
    NULLIF(btrim(COALESCE(p_catatan, '')), ''),
    v_user_id
  )
  RETURNING id INTO v_log_id;

  RETURN jsonb_build_object(
    'id_log',       v_log_id,
    'id_kloter',    v_kloter.id,
    'alasan',       v_alasan,
    'lokasi',       v_lokasi,
    'stok_gudang',  v_kloter.stok_gudang,
    'stok_display', v_kloter.stok_display
  );
END;
$$;

-- ============================================================================
-- RPC 5: rpc_simpan_opname
-- Atomik: hitung selisih & status, simpan stok_opname + opsional sinkronisasi stok
-- ============================================================================
CREATE OR REPLACE FUNCTION public.rpc_simpan_opname(
  p_id_kloter        bigint,
  p_stok_fisik       integer,
  p_lokasi           text    DEFAULT 'display',
  p_tanggal_opname   date    DEFAULT CURRENT_DATE,
  p_terapkan_ke_stok boolean DEFAULT true,
  p_catatan          text    DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id     uuid := auth.uid();
  v_lokasi      text := lower(btrim(COALESCE(p_lokasi, 'display')));
  v_tgl_opname  date := COALESCE(p_tanggal_opname, CURRENT_DATE);
  v_terapkan    boolean := COALESCE(p_terapkan_ke_stok, true);
  v_kloter      public.kloter_stok%ROWTYPE;
  v_stok_sistem integer;
  v_selisih     integer;
  v_status      text;
  v_opname_id   bigint;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Unauthorized: silakan login terlebih dahulu.';
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.profiles WHERE id = v_user_id) THEN
    RAISE EXCEPTION 'Profil pengguna tidak ditemukan.';
  END IF;

  IF v_lokasi NOT IN ('display', 'gudang') THEN
    RAISE EXCEPTION 'Lokasi opname harus display atau gudang.';
  END IF;

  IF p_stok_fisik IS NULL OR p_stok_fisik < 0 THEN
    RAISE EXCEPTION 'Stok fisik harus berupa bilangan bulat 0 atau lebih.';
  END IF;

  IF v_tgl_opname > CURRENT_DATE THEN
    RAISE EXCEPTION 'Tanggal opname tidak boleh melebihi hari ini.';
  END IF;

  SELECT k.*
  INTO v_kloter
  FROM public.kloter_stok k
  JOIN public.barang b ON b.id = k.id_barang
  WHERE k.id = p_id_kloter
    AND k.is_deleted = false
    AND b.is_deleted = false
  FOR UPDATE OF k;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Kloter stok tidak ditemukan.';
  END IF;

  v_stok_sistem := CASE
    WHEN v_lokasi = 'display' THEN v_kloter.stok_display
    ELSE v_kloter.stok_gudang
  END;

  v_selisih := p_stok_fisik - v_stok_sistem;
  v_status  := CASE
    WHEN v_selisih = 0 THEN 'sesuai'
    WHEN v_selisih < 0 THEN 'kurang'
    ELSE 'lebih'
  END;

  INSERT INTO public.stok_opname (
    id_kloter,
    lokasi,
    tanggal_opname,
    stok_sistem,
    stok_fisik,
    selisih,
    status,
    catatan,
    user_id
  )
  VALUES (
    v_kloter.id,
    v_lokasi,
    v_tgl_opname,
    v_stok_sistem,
    p_stok_fisik,
    v_selisih,
    v_status,
    NULLIF(btrim(COALESCE(p_catatan, '')), ''),
    v_user_id
  )
  RETURNING id INTO v_opname_id;

  IF v_terapkan THEN
    IF v_lokasi = 'display' THEN
      UPDATE public.kloter_stok
      SET stok_display = p_stok_fisik
      WHERE id = v_kloter.id
      RETURNING * INTO v_kloter;
    ELSE
      UPDATE public.kloter_stok
      SET stok_gudang = p_stok_fisik
      WHERE id = v_kloter.id
      RETURNING * INTO v_kloter;
    END IF;
  END IF;

  RETURN jsonb_build_object(
    'id_opname',    v_opname_id,
    'id_kloter',    v_kloter.id,
    'lokasi',       v_lokasi,
    'stok_sistem',  v_stok_sistem,
    'stok_fisik',   p_stok_fisik,
    'selisih',      v_selisih,
    'status',       v_status,
    'diterapkan',   v_terapkan,
    'stok_gudang',  v_kloter.stok_gudang,
    'stok_display', v_kloter.stok_display
  );
END;
$$;

-- Izinkan eksekusi RPC hanya untuk pengguna yang sudah login (authenticated)
REVOKE ALL ON FUNCTION public.rpc_dashboard_ringkasan(integer, integer) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.rpc_barang_masuk(bigint, integer, date, bigint, text, date, text, text) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.rpc_pindah_gudang_ke_display(bigint, integer, date, text, text) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.rpc_kurangi_stok(bigint, text, text, integer, date, text) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.rpc_simpan_opname(bigint, integer, text, date, boolean, text) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION public.rpc_dashboard_ringkasan(integer, integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.rpc_barang_masuk(bigint, integer, date, bigint, text, date, text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.rpc_pindah_gudang_ke_display(bigint, integer, date, text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.rpc_kurangi_stok(bigint, text, text, integer, date, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.rpc_simpan_opname(bigint, integer, text, date, boolean, text) TO authenticated;
