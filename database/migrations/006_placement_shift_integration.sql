-- 006_placement_shift_integration.sql
-- Mengintegrasikan penempatan_karyawan dengan jadwal_umum_cabang (id_jadwal_umum)
-- sehingga admin dapat menentukan shift spesifik (Shift Pagi / Shift Siang / Shift Reguler)
-- saat mengatur penempatan cabang karyawan.

ALTER TABLE penempatan_karyawan
  ADD COLUMN IF NOT EXISTS id_jadwal_umum BIGINT REFERENCES jadwal_umum_cabang(id_jadwal_umum) ON DELETE SET NULL;

CREATE INDEX IF NOT EXISTS idx_penempatan_jadwal_umum
  ON penempatan_karyawan(id_jadwal_umum);
