-- ============================================================================
-- SKEMA BASIS DATA SISTEM PRESENSI KARYAWAN TOKO MIMICI (SDD Versi 2.0)
-- DBMS: PostgreSQL (6 Entitas Inti)
-- ============================================================================

-- 1. Tabel Master Cabang Operasional
CREATE TABLE IF NOT EXISTS cabang (
  id_cabang INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  kode_cabang VARCHAR(30) NOT NULL UNIQUE,
  nama_cabang VARCHAR(100) NOT NULL UNIQUE,
  alamat TEXT,
  tautan_google_maps TEXT,
  latitude DECIMAL(10, 7) NOT NULL CHECK (latitude BETWEEN -90 AND 90),
  longitude DECIMAL(10, 7) NOT NULL CHECK (longitude BETWEEN -180 AND 180),
  radius_meter INTEGER NOT NULL DEFAULT 100 CHECK (radius_meter > 0),
  status_cabang VARCHAR(20) NOT NULL DEFAULT 'aktif' CHECK (status_cabang IN ('aktif', 'nonaktif')),
  dibuat_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  diperbarui_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 2. Tabel Master Jadwal Shift Cabang
CREATE TABLE IF NOT EXISTS shift (
  id_shift INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_cabang INTEGER NOT NULL REFERENCES cabang(id_cabang) ON DELETE CASCADE,
  nama_shift VARCHAR(100) NOT NULL,
  jam_masuk TIME NOT NULL,
  jam_pulang TIME,
  toleransi_menit INTEGER NOT NULL DEFAULT 10 CHECK (toleransi_menit >= 0),
  aktif BOOLEAN NOT NULL DEFAULT TRUE,
  dibuat_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  diperbarui_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 3. Tabel Pengguna (Akun Admin & Karyawan + Penempatan Aktif)
CREATE TABLE IF NOT EXISTS pengguna (
  id_pengguna INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  nama_pengguna VARCHAR(80) NOT NULL UNIQUE,
  email VARCHAR(160) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  peran VARCHAR(20) NOT NULL CHECK (peran IN ('admin', 'karyawan')),
  status_akun VARCHAR(20) NOT NULL DEFAULT 'aktif' CHECK (status_akun IN ('aktif', 'nonaktif')),
  nomor_induk VARCHAR(50) UNIQUE,
  nama_lengkap VARCHAR(160) NOT NULL,
  nomor_telepon VARCHAR(30),
  tanggal_bergabung DATE,
  hari_libur VARCHAR(100),
  id_cabang INTEGER REFERENCES cabang(id_cabang) ON DELETE SET NULL,
  id_shift INTEGER REFERENCES shift(id_shift) ON DELETE SET NULL,
  dibuat_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  diperbarui_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Proteksi ketat maksimal 1 akun Administrator di seluruh sistem
CREATE UNIQUE INDEX IF NOT EXISTS uq_pengguna_single_admin
  ON pengguna (peran)
  WHERE peran = 'admin';

-- 4. Tabel Operasional Absensi Harian
CREATE TABLE IF NOT EXISTS absensi (
  id_absensi INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_pengguna INTEGER NOT NULL REFERENCES pengguna(id_pengguna) ON DELETE CASCADE,
  id_cabang INTEGER NOT NULL REFERENCES cabang(id_cabang) ON DELETE RESTRICT,
  tanggal DATE NOT NULL,
  waktu_masuk TIMESTAMP,
  waktu_pulang TIMESTAMP,
  status_absensi VARCHAR(30) NOT NULL DEFAULT 'Hadir'
    CHECK (status_absensi IN ('Hadir', 'Terlambat', 'Alfa', 'Izin', 'Sakit', 'Libur')),
  menit_terlambat INTEGER NOT NULL DEFAULT 0 CHECK (menit_terlambat >= 0),
  potongan DECIMAL(12, 2) NOT NULL DEFAULT 0 CHECK (potongan >= 0),
  latitude_masuk DECIMAL(10, 7),
  longitude_masuk DECIMAL(10, 7),
  latitude_pulang DECIMAL(10, 7),
  longitude_pulang DECIMAL(10, 7),
  foto_masuk TEXT,
  foto_pulang TEXT,
  device_id VARCHAR(100),
  device_info TEXT,
  catatan TEXT,
  dikoreksi_oleh INTEGER REFERENCES pengguna(id_pengguna) ON DELETE SET NULL,
  dikoreksi_pada TIMESTAMP,
  dibuat_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  diperbarui_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE (id_pengguna, tanggal)
);

-- 5. Tabel Pengajuan Izin & Sakit (+ Keputusan Verifikasi Admin)
CREATE TABLE IF NOT EXISTS pengajuan (
  id_pengajuan INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_pengguna INTEGER NOT NULL REFERENCES pengguna(id_pengguna) ON DELETE CASCADE,
  jenis VARCHAR(20) NOT NULL
    CHECK (jenis IN ('sakit', 'izin_pribadi', 'izin_keluarga', 'izin_terlambat')),
  tanggal_mulai DATE NOT NULL,
  tanggal_selesai DATE NOT NULL CHECK (tanggal_selesai >= tanggal_mulai),
  alasan TEXT NOT NULL,
  bukti_file TEXT NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'menunggu'
    CHECK (status IN ('menunggu', 'disetujui', 'ditolak')),
  diputuskan_oleh INTEGER REFERENCES pengguna(id_pengguna) ON DELETE SET NULL,
  diputuskan_pada TIMESTAMP,
  catatan_admin TEXT,
  dibuat_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  diperbarui_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 6. Tabel Parameter Aturan Potongan / Denda
CREATE TABLE IF NOT EXISTS aturan_potongan (
  id_aturan INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  kondisi VARCHAR(30) NOT NULL UNIQUE
    CHECK (kondisi IN ('terlambat', 'izin_pribadi', 'alfa')),
  nominal DECIMAL(12, 2) NOT NULL CHECK (nominal >= 0),
  satuan VARCHAR(20) NOT NULL CHECK (satuan IN ('per_menit', 'per_hari')),
  aktif BOOLEAN NOT NULL DEFAULT TRUE,
  dibuat_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  diperbarui_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indeks Performa Query
CREATE INDEX IF NOT EXISTS idx_absensi_tanggal ON absensi(tanggal);
CREATE INDEX IF NOT EXISTS idx_absensi_pengguna_tanggal ON absensi(id_pengguna, tanggal);
CREATE INDEX IF NOT EXISTS idx_absensi_device_tanggal ON absensi(tanggal, device_id);
CREATE INDEX IF NOT EXISTS idx_pengajuan_status ON pengajuan(status);

-- Data Awal Parameter Denda (Sesuai SDD Bab 4.2 & Bab 6)
INSERT INTO aturan_potongan (kondisi, nominal, satuan) VALUES
  ('terlambat', 1000.00, 'per_menit'),
  ('izin_pribadi', 65000.00, 'per_hari'),
  ('alfa', 100000.00, 'per_hari')
ON CONFLICT (kondisi) DO NOTHING;

-- Data Awal 6 Cabang Toko Mimici
INSERT INTO cabang (kode_cabang, nama_cabang, latitude, longitude, radius_meter) VALUES
  ('PAKUAN', 'Pakuan', -6.5950000, 106.8000000, 100),
  ('BOTANI', 'Botani', -6.6020000, 106.8060000, 100),
  ('AZIMAR', 'Azimar', -6.5900000, 106.7900000, 100),
  ('ATS', 'ATS', -6.5800000, 106.8100000, 100),
  ('WARUNG_NANGKA', 'Warung Nangka', -6.5700000, 106.8200000, 100),
  ('CIAPUS', 'Ciapus', -6.6500000, 106.7500000, 100)
ON CONFLICT (kode_cabang) DO NOTHING;
