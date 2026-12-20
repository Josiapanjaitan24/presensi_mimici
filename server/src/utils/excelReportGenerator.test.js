import test from "node:test";
import assert from "node:assert/strict";
import ExcelJS from "exceljs";
import { buildExcelWorkbook } from "./excelReportGenerator.js";

function createMockPool(employeeCount, branchCount = 7) {
  const branches = Array.from({ length: branchCount }, (_, idx) => ({
    id_cabang: idx + 1,
    kode_cabang: `CB${idx + 1}`,
    nama_cabang:
      idx === 6 ? "Apartemen Menara Cawang" : `Cabang ${idx + 1}`,
  }));

  const employees = Array.from({ length: employeeCount }, (_, idx) => ({
    id_karyawan: idx + 1,
    nip: `EMP00${idx + 1}`,
    nama_lengkap: `Karyawan ${idx + 1}`,
    hari_libur: ["Minggu"],
    cabang_utama: branches[0]?.nama_cabang || "Belum Ditentukan",
    id_cabang_utama: branches[0]?.id_cabang || null,
  }));

  const attendance =
    employeeCount > 0 && branchCount > 0
      ? [
          {
            id_absensi: 1,
            id_jadwal: 1,
            tanggal: "2026-12-01",
            id_cabang: branches[0].id_cabang,
            nama_cabang: branches[0].nama_cabang,
            id_karyawan: employees[0].id_karyawan,
            nip: employees[0].nip,
            nama_lengkap: employees[0].nama_lengkap,
            hari_libur: employees[0].hari_libur,
            jam_masuk: "08:00:00",
            jam_pulang: "14:00:00",
            toleransi_menit: 10,
            status_jadwal: "kerja",
            waktu_masuk: "2026-12-01T01:15:00.000Z",
            waktu_pulang: "2026-12-01T07:05:00.000Z",
            status_absensi: "Terlambat",
            menit_terlambat: 5,
            catatan: "-",
          },
        ]
      : [];

  return {
    async query(sql) {
      if (sql.includes("FROM cabang")) return { rows: branches };
      if (sql.includes("FROM karyawan k")) return { rows: employees };
      if (sql.includes("FROM jadwal_kerja j")) return { rows: attendance };
      return { rows: [] };
    },
  };
}

test("buildExcelWorkbook berhasil untuk jumlah karyawan 0 s.d. 6 tanpa tabrakan merge cell", async () => {
  for (const empCount of [0, 1, 2, 3, 4, 5, 6]) {
    const mockPool = createMockPool(empCount, 7);
    const wb = await buildExcelWorkbook(mockPool, "2026-12-01", "2026-12-31");
    const buffer = await wb.xlsx.writeBuffer();
    assert.ok(
      buffer.byteLength > 0,
      `Buffer Excel harus tidak kosong untuk ${empCount} karyawan`,
    );

    const parsed = new ExcelJS.Workbook();
    await parsed.xlsx.load(buffer);
    const sheet1 = parsed.getWorksheet("Rekap Presensi Bulanan");
    const sheet2 = parsed.getWorksheet("Rekap Penggajian (Payroll)");
    const sheet3 = parsed.getWorksheet("Log Detail Presensi");
    assert.ok(sheet1 && sheet2 && sheet3);
  }
});
