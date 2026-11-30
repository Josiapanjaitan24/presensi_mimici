# Sistem Presensi Karyawan Toko Mimici

Aplikasi berbasis web untuk pencatatan presensi harian karyawan, validasi lokasi GPS (*geofencing*), bukti foto kamera langsung (*anti-fraud*), pengelolaan pengajuan izin/sakit, serta rekapitulasi dan ekspor laporan bulanan (`.xlsx`) di seluruh cabang Toko Mimici.

## Fitur Utama

- **Autentikasi & Hak Akses (*Role-Based Access Control*)** — Pemisahan portal Karyawan (`/` atau `/karyawan`) dan portal Administrator (`/admin`).
- **Presensi Kamera & Geofencing GPS** — Validasi radius koordinat cabang secara langsung disertai *watermark* waktu/cabang pada foto selfie dan pencatatan identitas perangkat (`device_id`) anti-titip absen.
- **Manajemen Master Data Multi-Cabang** — Pengelolaan data karyawan, cabang operasional, jadwal/shift kerja, serta hari libur rutin mingguan.
- **Pengajuan & Verifikasi Izin/Sakit** — Pengajuan mandiri beserta bukti lampiran dan persetujuan/penolakan oleh Administrator.
- **Rekapitulasi Otomatis & Ekspor Excel** — Perhitungan keterlambatan dan potongan kehadiran otomatis serta unduhan laporan `.xlsx` siap *payroll*.

## Teknologi

| Komponen | Teknologi |
| :--- | :--- |
| **Frontend** | React 19, Vite 8, HTML5 Camera & Web Geolocation API |
| **Backend** | Node.js, Express 5, JWT, Bcrypt, ExcelJS |
| **Database** | PostgreSQL (Neon Cloud / Lokal) |
| **Deployment** | Vercel |

## Struktur Direktori

- `client/` — Aplikasi antarmuka pengguna (React + Vite)
- `server/` — REST API, autentikasi, validasi bisnis, dan generator laporan Excel
- `database/` — Skema basis data PostgreSQL (`v2_baru_6_tabel_sdd.sql` sesuai SDD v2.0, serta folder arsip `v1_lama_11_tabel/`)

## Cara Menjalankan Proyek Secara Lokal

### 1. Menjalankan Frontend (`client`)

```bash
cd client
npm install
npm run dev
```

Aplikasi dapat diakses melalui:
- **Portal Karyawan:** `http://localhost:5173/`
- **Portal Administrator:** `http://localhost:5173/admin`

> **Tips:** Untuk menghubungkan frontend lokal ke API produksi tanpa menjalankan database lokal, buat berkas `client/.env.local` berisi:
> ```env
> VITE_API_URL=https://presensi-mimici.vercel.app/api
> ```

### 2. Menjalankan Backend (`server`)

```bash
cd server
npm install
```

Salin berkas `.env.example` menjadi `.env`, sesuaikan kredensial PostgreSQL dan `JWT_SECRET`, lalu jalankan:

```bash
npm run dev
```

## Tim Pengembang — Kelompok 1 (4KA14)

Program Studi Sistem Informasi, Fakultas Ilmu Komputer dan Teknologi Informasi, Universitas Gunadarma (2026):
- **Daffa Dzakwan Pratama** — Project Manager
- **Desta Kaisya** — System Designer & Technical Writer
- **Enjy Putri Zoelma** — System Analyst & Technical Writer
- **Josia Panjaitan** — Programmer & Tester
