# Audit Kualitas Data — Kopma (Modul 15)

- **Nama:** Vicky Pradana (25430047)
- **Basis Data:** `kopma_47`
- **Sumber Data:** `anggota_impor` (10 baris) -> `anggota_bersih` -> `anggota`

## 1. Profil Kualitas Awal (Sebelum Pembersihan)

| dimensi | masalah | jumlah kasus |
| --- | --- | --- |
| kelengkapan | nama kosong | 1 |
| validitas | nim bukan 10 digit (ada strip) | 2 |
| keunikan | nim sudah terdaftar di `anggota` | 1 |
| validitas | hp tidak baku (`+62`, tanpa `0`, strip, `null`, terlalu pendek) | 6 |
| keunikan | nim ganda di dalam berkas impor | 1 pasang (baris 1 & 9) |
| validitas | tanggal tidak valid (`31/09/2026`) | 1 |
| konsistensi | nama prodi tidak seragam (`ilkom`, `ik`, `si`, `ti`, `pend. matematika`, spasi ganda) | 6 |

## 2. Tabel Prioritas dan Tindakan (D.2)

| prioritas | dampak bisnis | masalah | tindakan |
| --- | --- | --- | --- |
| 1 (tinggi) | pelanggaran ab-05 / diskon ganda | nim sudah terdaftar & nim ganda dalam berkas | tolak baris duplikat & kembalikan ke panitia |
| 2 (tinggi) | data identitas cacat / error simpan | nama kosong & tanggal mustahil (`31/09/2026`) | tolak & kembalikan ke panitia untuk diperbaiki |
| 3 (sedang) | laporan per prodi terpecah | format nim bertanda strip & singkatan prodi | perbaiki otomatis di tabel penampung (`anggota_bersih`) |
| 4 (rendah) | estetika & data opsional | huruf kapital nama & no hp tidak baku/kosong | perbaiki otomatis format hp (`+62`/`8` -> `08`), terima `null` dengan catatan jika hp tidak valid |

## 3. Hasil Sesudah Pembersihan & Pemindahan (D.4)

- **Total baris impor:** 10 baris
- **Lolos & masuk tabel `anggota`:** 6 anggota baru (`A-0467` s.d. `A-0472`)
  - 0 nama kosong, 0 nim bukan 10 digit, 0 hp salah format (4 hp baku `08...`, 2 diterima `null` sesuai prinsip minimalisasi data pribadi).
- **Ditolak (dikembalikan ke panitia):** 4 baris

| baris | nim | nama | alasan ditolak |
| --- | --- | --- | --- |
| 4 | `2543004701` | andi saputra | nim sudah terdaftar di tabel `anggota` |
| 6 | `2601010005` | *(kosong)* | nama kosong |
| 8 | `2601010007` | fajar nugroho | tanggal tidak valid (`31/09/2026`) |
| 9 | `2601010001` | nadia putri | nim ganda di dalam berkas (duplikat baris 1) |
