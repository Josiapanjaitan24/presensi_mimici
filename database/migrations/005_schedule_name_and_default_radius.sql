-- 005_schedule_name_and_default_radius.sql
-- 1. Menambahkan kolom kode_jadwal dan nama_jadwal pada jadwal_umum_cabang agar nama shift (Pagi/Siang/Reguler) tersimpan dan tampil di web.
-- 2. Menetapkan aturan default radius cabang menjadi 20 meter.

ALTER TABLE jadwal_umum_cabang
  ADD COLUMN IF NOT EXISTS kode_jadwal VARCHAR(50),
  ADD COLUMN IF NOT EXISTS nama_jadwal VARCHAR(100);

-- Backfill nama_jadwal untuk data jadwal cabang yang sudah ada apabila masih NULL
UPDATE jadwal_umum_cabang
SET
  nama_jadwal = CASE
    WHEN jam_masuk >= TIME '13:00:00' THEN 'Shift Siang'
    WHEN jam_masuk < TIME '10:00:00' AND jam_pulang IS NOT NULL AND jam_pulang <= TIME '15:30:00' THEN 'Shift Pagi'
    ELSE 'Shift Reguler'
  END,
  kode_jadwal = CASE
    WHEN jam_masuk >= TIME '13:00:00' THEN 'SHIFT_SIANG'
    WHEN jam_masuk < TIME '10:00:00' AND jam_pulang IS NOT NULL AND jam_pulang <= TIME '15:30:00' THEN 'SHIFT_PAGI'
    ELSE 'REGULER'
  END
WHERE nama_jadwal IS NULL OR TRIM(nama_jadwal) = '';

-- Tetapkan aturan default radius cabang menjadi 20 meter untuk cabang baru
ALTER TABLE cabang
  ALTER COLUMN radius_meter SET DEFAULT 20;
