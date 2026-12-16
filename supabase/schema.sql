-- ============================================================================
-- SIGKP Mobile & Web — Skema Database PostgreSQL (Supabase)
-- ============================================================================
-- Urutan eksekusi di Supabase SQL Editor:
--   1. supabase/schema.sql        (file ini)
--   2. supabase/views_and_rpc.sql
--   3. supabase/seed.sql          (opsional, untuk data contoh testing)
--
-- Catatan desain:
--   - 7 tabel inti: profiles, barang, kloter_stok, log_barang_masuk,
--     log_pergerakan, log_pengurangan, stok_opname.
--   - Seluruh kuantitas dijaga dengan CHECK (>= 0) / CHECK (> 0).
--   - Soft delete pada barang & kloter_stok (is_deleted = true) agar riwayat
--     transaksi tetap utuh (ON DELETE RESTRICT).
--   - Mutasi kloter_stok & tabel log hanya diizinkan melalui fungsi RPC atomik
--     di views_and_rpc.sql (RLS memblokir UPDATE/INSERT langsung dari client).
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. Tabel profiles (terhubung ke auth.users)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.profiles (
  id         uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  username   text NOT NULL,
  nama       text NOT NULL,
  role       text NOT NULL DEFAULT 'staf' CHECK (role IN ('admin', 'staf')),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT uq_profiles_username UNIQUE (username),
  CONSTRAINT chk_profiles_username_format CHECK (username = lower(btrim(username)) AND length(btrim(username)) >= 3)
);

-- ----------------------------------------------------------------------------
-- 2. Helper Role (dipakai oleh trigger & RLS policies)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.profiles
    WHERE id = auth.uid()
      AND role = 'admin'
  );
$$;

-- Trigger otomatis membuat baris profiles saat user baru dibuat di auth.users.
-- Role selalu default 'staf' demi mencegah privilege escalation saat registrasi;
-- promosi ke 'admin' dilakukan lewat SQL Editor / Admin backend.
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_username text;
  v_nama     text;
BEGIN
  v_username := lower(btrim(COALESCE(
    NULLIF(NEW.raw_user_meta_data ->> 'username', ''),
    split_part(COALESCE(NEW.email, NEW.id::text), '@', 1)
  )));

  IF length(v_username) < 3 THEN
    v_username := 'user_' || left(NEW.id::text, 8);
  END IF;

  v_nama := btrim(COALESCE(
    NULLIF(NEW.raw_user_meta_data ->> 'nama', ''),
    initcap(replace(v_username, '_', ' '))
  ));

  INSERT INTO public.profiles (id, username, nama, role)
  VALUES (NEW.id, v_username, v_nama, 'staf')
  ON CONFLICT (id) DO NOTHING;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Cegah non-admin mengubah kolom role pada profiles sendiri
CREATE OR REPLACE FUNCTION public.prevent_non_admin_role_change()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF NEW.role IS DISTINCT FROM OLD.role AND auth.uid() IS NOT NULL AND NOT public.is_admin() THEN
    RAISE EXCEPTION 'Hanya admin yang diizinkan mengubah role pengguna.';
  END IF;
  NEW.updated_at := now();
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_profiles_guard_role ON public.profiles;
CREATE TRIGGER trg_profiles_guard_role
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.prevent_non_admin_role_change();

-- ----------------------------------------------------------------------------
-- 3. Tabel barang (Master Produk — selaras Mobile PPB & Web PPWB)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.barang (
  id           bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  sku          text NOT NULL,
  nama_barang  text NOT NULL,
  brand        text NOT NULL DEFAULT '',
  varian       text NOT NULL DEFAULT '',
  kategori     text NOT NULL DEFAULT 'Umum',
  satuan       text NOT NULL DEFAULT 'pcs',
  stok_minimum integer NOT NULL DEFAULT 10 CHECK (stok_minimum >= 0),
  foto_url     text,
  is_deleted   boolean NOT NULL DEFAULT false,
  created_at   timestamptz NOT NULL DEFAULT now(),
  updated_at   timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT uq_barang_sku UNIQUE (sku),
  CONSTRAINT chk_barang_sku_nonempty CHECK (length(btrim(sku)) > 0),
  CONSTRAINT chk_barang_nama_nonempty CHECK (length(btrim(nama_barang)) > 0)
);

CREATE INDEX IF NOT EXISTS idx_barang_active_sku
  ON public.barang (sku)
  WHERE is_deleted = false;

CREATE INDEX IF NOT EXISTS idx_barang_active_nama
  ON public.barang (nama_barang)
  WHERE is_deleted = false;

CREATE INDEX IF NOT EXISTS idx_barang_active_kategori
  ON public.barang (kategori)
  WHERE is_deleted = false;

-- ----------------------------------------------------------------------------
-- 4. Tabel kloter_stok (Batch & Kedaluwarsa FEFO)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.kloter_stok (
  id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_barang           bigint NOT NULL REFERENCES public.barang(id) ON DELETE RESTRICT,
  nama_kloter         text NOT NULL,
  tanggal_kedaluwarsa date NOT NULL,
  lokasi_rak          text,
  jumlah_awal         integer NOT NULL DEFAULT 0 CHECK (jumlah_awal >= 0),
  stok_gudang         integer NOT NULL DEFAULT 0 CHECK (stok_gudang >= 0),
  stok_display        integer NOT NULL DEFAULT 0 CHECK (stok_display >= 0),
  is_deleted          boolean NOT NULL DEFAULT false,
  created_at          timestamptz NOT NULL DEFAULT now(),
  updated_at          timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT chk_kloter_nama_nonempty CHECK (length(btrim(nama_kloter)) > 0)
);

CREATE INDEX IF NOT EXISTS idx_kloter_barang_fefo
  ON public.kloter_stok (id_barang, tanggal_kedaluwarsa ASC)
  WHERE is_deleted = false;

CREATE INDEX IF NOT EXISTS idx_kloter_ed
  ON public.kloter_stok (tanggal_kedaluwarsa ASC)
  WHERE is_deleted = false;

-- ----------------------------------------------------------------------------
-- 5. Tabel log_barang_masuk (Append-only)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.log_barang_masuk (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_kloter     bigint NOT NULL REFERENCES public.kloter_stok(id) ON DELETE RESTRICT,
  jumlah        integer NOT NULL CHECK (jumlah > 0),
  tanggal_masuk date NOT NULL DEFAULT CURRENT_DATE,
  lokasi_rak    text,
  catatan       text,
  user_id       uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  created_at    timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_log_masuk_kloter  ON public.log_barang_masuk (id_kloter);
CREATE INDEX IF NOT EXISTS idx_log_masuk_tanggal ON public.log_barang_masuk (tanggal_masuk DESC, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_log_masuk_user    ON public.log_barang_masuk (user_id);

-- ----------------------------------------------------------------------------
-- 6. Tabel log_pergerakan (Gudang -> Display, Append-only)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.log_pergerakan (
  id             bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_kloter      bigint NOT NULL REFERENCES public.kloter_stok(id) ON DELETE RESTRICT,
  jumlah_pindah  integer NOT NULL CHECK (jumlah_pindah > 0),
  tanggal_pindah date NOT NULL DEFAULT CURRENT_DATE,
  letak_rak      text,
  catatan        text,
  user_id        uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  created_at     timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_log_pergerakan_kloter  ON public.log_pergerakan (id_kloter);
CREATE INDEX IF NOT EXISTS idx_log_pergerakan_tanggal ON public.log_pergerakan (tanggal_pindah DESC, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_log_pergerakan_user    ON public.log_pergerakan (user_id);

-- ----------------------------------------------------------------------------
-- 7. Tabel log_pengurangan (Gabungan Terjual / Return, Append-only)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.log_pengurangan (
  id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_kloter  bigint NOT NULL REFERENCES public.kloter_stok(id) ON DELETE RESTRICT,
  alasan     text NOT NULL CHECK (alasan IN ('terjual', 'return')),
  lokasi     text NOT NULL CHECK (lokasi IN ('gudang', 'display')),
  jumlah     integer NOT NULL CHECK (jumlah > 0),
  tanggal    date NOT NULL DEFAULT CURRENT_DATE,
  catatan    text,
  user_id    uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_log_pengurangan_kloter  ON public.log_pengurangan (id_kloter);
CREATE INDEX IF NOT EXISTS idx_log_pengurangan_alasan  ON public.log_pengurangan (alasan);
CREATE INDEX IF NOT EXISTS idx_log_pengurangan_tanggal ON public.log_pengurangan (tanggal DESC, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_log_pengurangan_user    ON public.log_pengurangan (user_id);

-- ----------------------------------------------------------------------------
-- 8. Tabel stok_opname (Rekonsiliasi Fisik vs Sistem, Append-only)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.stok_opname (
  id             bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_kloter      bigint NOT NULL REFERENCES public.kloter_stok(id) ON DELETE RESTRICT,
  lokasi         text NOT NULL DEFAULT 'display' CHECK (lokasi IN ('display', 'gudang')),
  tanggal_opname date NOT NULL DEFAULT CURRENT_DATE,
  stok_sistem    integer NOT NULL CHECK (stok_sistem >= 0),
  stok_fisik     integer NOT NULL CHECK (stok_fisik >= 0),
  selisih        integer NOT NULL,
  status         text NOT NULL CHECK (status IN ('sesuai', 'kurang', 'lebih')),
  catatan        text,
  user_id        uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  created_at     timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_opname_kloter  ON public.stok_opname (id_kloter);
CREATE INDEX IF NOT EXISTS idx_opname_status  ON public.stok_opname (status);
CREATE INDEX IF NOT EXISTS idx_opname_tanggal ON public.stok_opname (tanggal_opname DESC, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_opname_user    ON public.stok_opname (user_id);

-- ----------------------------------------------------------------------------
-- 9. Trigger updated_at otomatis untuk barang & kloter_stok
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at := now();
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_barang_updated_at ON public.barang;
CREATE TRIGGER trg_barang_updated_at
  BEFORE UPDATE ON public.barang
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS trg_kloter_updated_at ON public.kloter_stok;
CREATE TRIGGER trg_kloter_updated_at
  BEFORE UPDATE ON public.kloter_stok
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- ----------------------------------------------------------------------------
-- 10. Row Level Security (RLS) — Ketat untuk 2 Role (admin & staf)
-- ----------------------------------------------------------------------------
ALTER TABLE public.profiles         ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.barang           ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.kloter_stok      ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.log_barang_masuk ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.log_pergerakan   ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.log_pengurangan  ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.stok_opname      ENABLE ROW LEVEL SECURITY;

-- profiles: baca semua profil (untuk nama petugas di log), edit profil sendiri atau admin
DROP POLICY IF EXISTS "profiles_select_authenticated" ON public.profiles;
CREATE POLICY "profiles_select_authenticated"
  ON public.profiles FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "profiles_update_self_or_admin" ON public.profiles;
CREATE POLICY "profiles_update_self_or_admin"
  ON public.profiles FOR UPDATE
  TO authenticated
  USING (id = auth.uid() OR public.is_admin())
  WITH CHECK (id = auth.uid() OR public.is_admin());

-- barang: baca & tambah untuk admin/staf; update aktif untuk staf; soft delete HANYA admin; hard delete diblokir
DROP POLICY IF EXISTS "barang_select_authenticated" ON public.barang;
CREATE POLICY "barang_select_authenticated"
  ON public.barang FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "barang_insert_authenticated" ON public.barang;
CREATE POLICY "barang_insert_authenticated"
  ON public.barang FOR INSERT
  TO authenticated
  WITH CHECK (is_deleted = false);

DROP POLICY IF EXISTS "barang_update_staf_active_only" ON public.barang;
CREATE POLICY "barang_update_staf_active_only"
  ON public.barang FOR UPDATE
  TO authenticated
  USING (is_deleted = false)
  WITH CHECK (is_deleted = false);

DROP POLICY IF EXISTS "barang_update_admin_all" ON public.barang;
CREATE POLICY "barang_update_admin_all"
  ON public.barang FOR UPDATE
  TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

-- kloter_stok & tabel log: HANYA SELECT untuk authenticated.
-- Seluruh INSERT/UPDATE stok & log wajib melalui fungsi RPC atomik di views_and_rpc.sql.
DROP POLICY IF EXISTS "kloter_select_authenticated" ON public.kloter_stok;
CREATE POLICY "kloter_select_authenticated"
  ON public.kloter_stok FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "log_masuk_select_authenticated" ON public.log_barang_masuk;
CREATE POLICY "log_masuk_select_authenticated"
  ON public.log_barang_masuk FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "log_pergerakan_select_authenticated" ON public.log_pergerakan;
CREATE POLICY "log_pergerakan_select_authenticated"
  ON public.log_pergerakan FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "log_pengurangan_select_authenticated" ON public.log_pengurangan;
CREATE POLICY "log_pengurangan_select_authenticated"
  ON public.log_pengurangan FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "stok_opname_select_authenticated" ON public.stok_opname;
CREATE POLICY "stok_opname_select_authenticated"
  ON public.stok_opname FOR SELECT
  TO authenticated
  USING (true);

-- ----------------------------------------------------------------------------
-- 11. Supabase Storage Bucket: produk-foto (opsional untuk foto produk)
-- ----------------------------------------------------------------------------
INSERT INTO storage.buckets (id, name, public)
VALUES ('produk-foto', 'produk-foto', true)
ON CONFLICT (id) DO NOTHING;

DROP POLICY IF EXISTS "produk_foto_public_read" ON storage.objects;
CREATE POLICY "produk_foto_public_read"
  ON storage.objects FOR SELECT
  TO public
  USING (bucket_id = 'produk-foto');

DROP POLICY IF EXISTS "produk_foto_auth_upload" ON storage.objects;
CREATE POLICY "produk_foto_auth_upload"
  ON storage.objects FOR INSERT
  TO authenticated
  WITH CHECK (bucket_id = 'produk-foto');

DROP POLICY IF EXISTS "produk_foto_auth_update" ON storage.objects;
CREATE POLICY "produk_foto_auth_update"
  ON storage.objects FOR UPDATE
  TO authenticated
  USING (bucket_id = 'produk-foto');

DROP POLICY IF EXISTS "produk_foto_admin_delete" ON storage.objects;
CREATE POLICY "produk_foto_admin_delete"
  ON storage.objects FOR DELETE
  TO authenticated
  USING (bucket_id = 'produk-foto' AND public.is_admin());
