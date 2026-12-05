# Audit Kualitas Data — PinkTech (Milestone Proyek 15)

- **Nama:** Vicky Pradana (25430047)
- **Basis Data:** `toko_daring_pinktech_47`
- **Sumber Data:** `pelanggan_impor` (10 baris) -> `pelanggan_bersih` -> `pelanggan`

## 1. Kerangka Kualitas Data PinkTech

| dimensi | parameter / aturan bisnis | target |
| --- | --- | --- |
| kelengkapan | `nama_pelanggan` dan `email_pelanggan` wajib terisi | 100% terisi |
| validitas | format email sah (`user@domain.tld`), `no_wa_pelanggan` baku `08...` (10–13 digit) atau `null` | 0 format salah |
| keunikan | satu email hanya untuk satu pelanggan (`uq_pelanggan_email`) | 0 duplikat |
| konsistensi | penulisan kota alamat baku (`Kota, Lampung`) | 100% seragam |
| akurasi | `no_wa_pelanggan` bukan nomor palsu/dummy (`080000000000`) | 0 nomor dummy |

## 2. Profil Kualitas Awal (Sebelum Pembersihan)

| dimensi | masalah | jumlah kasus | lolos constraint tabel utama? |
| --- | --- | --- | --- |
| kelengkapan | nama kosong (spasi saja) | 1 | ya (`VARCHAR NOT NULL` terima `'   '`) |
| validitas | email tanpa `@`/domain (`budi.santoso.mail`) | 1 | ya (tabel cuma cek `UNIQUE`) |
| keunikan | email sudah terdaftar (`arepp_99@example.com`) | 1 | tidak (`uq_pelanggan_email`) |
| keunikan | email ganda dalam berkas (`dina.putri@example.com`) | 1 pasang | tidak (`uq_pelanggan_email`) |
| validitas | no WA tidak baku (`+62`, tanpa `0`, strip, `null`) | 5 | ya (`VARCHAR(20)` longgar) |
| konsistensi | penulisan alamat tidak seragam (`BDL`, `metro`, spasi ganda) | 6 | ya (`TEXT` bebas) |
| **akurasi** | **no WA dummy/palsu (`080000000000`)** | **1** | **ya (lolos constraint & regex, hanya tertangkap audit!)** |

## 3. Tabel Prioritas dan Tindakan

| prioritas | dampak bisnis | masalah | tindakan |
| --- | --- | --- | --- |
| 1 (tinggi) | akun pelanggan ganda / bentrok login | email sudah terdaftar & email ganda dalam berkas | tolak baris duplikat |
| 2 (tinggi) | pesanan tidak bisa dikonfirmasi | nama kosong & format email tidak valid | tolak & kembalikan ke tim input |
| 3 (sedang) | kurir gagal menghubungi pelanggan | no WA dummy `080000000000` & format WA tidak baku | nomor dummy diubah jadi `null` (catat verifikasi), format `+62`/`8`/strip dinormalisasi ke `08...` |
| 4 (rendah) | laporan per wilayah tidak rapi | alamat tidak seragam (`BDL`, huruf kecil) & kapital nama | perbaiki otomatis di `pelanggan_bersih` |

## 4. Hasil Sesudah Pembersihan & Daftar Baris Ditolak

- **Total baris impor:** 10 baris
- **Lolos & masuk tabel `pelanggan`:** 6 pelanggan baru (`id_pelanggan` 6 s.d. 11)
  - 0 nama kosong, 0 email tidak valid, 0 no WA salah format/dummy, 2 no WA `null` (baris 6 kosong & baris 7 nomor dummy dibersihkan jadi `null` sesuai prinsip minimalisasi data).
- **Ditolak (4 baris):**

| baris | nama | email | alasan ditolak |
| --- | --- | --- | --- |
| 4 | arep duplikat | `arepp_99@example.com` | email sudah terdaftar di tabel `pelanggan` |
| 5 | *(kosong)* | `tanpanama@example.com` | nama kosong |
| 8 | budi santoso | `budi.santoso.mail` | format email tidak valid |
| 9 | dina putri | `dina.putri@example.com` | email ganda di dalam berkas impor (duplikat baris 1) |
