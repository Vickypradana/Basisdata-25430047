# identitas:
Nama: Vicky Pradana  
NIM: 25430047
Kelas:B

## Identitas Proyek

- Tema: Toko Daring
- Nama Organisasi: PinkTech
  pinktech tempat diamana dijual komputer, pc , laptop dan aksesoris serta berbagai produk untuk komputer

---

## Cara Instalasi Bersih (UAS)

1. pastiin xampp (mariadb 10.4.32) udah jalan dan akun `mhs_47` punya akses ke `toko_daring_pinktech_47`.
2. dari folder root repo (`basisdata-25430047`), jalanin di klien `mysql`:
   ```sql
   SOURCE install_uas_25430047.sql;
   ```
   *(otomatis jalan urut dari `p05_ddl_25430047.sql` -> `p06_data_25430047.sql` -> `p13_view_25430047.sql` -> `p15_kualitas_25430047.sql`.)*
   kalo pake **phpmyadmin**, tinggal impor keempat file itu berurutan (atau pake file gabungan 1x impor).
3. login pake `root` terus jalanin `p13_role_25430047.sql` (ganti `<password_...>` pake password lokal).
4. kalo mau ngetes transaksi utama sama pelunasan utang desain (`ab-04` & `ab-06`), jalanin `p14_transaksi_25430047.sql`.

---

## Daftar Peran dan Hak Akses (Modul 13)

semua peran cuma dikasih hak `select` ke view masing-masing dan langsung ditolak (`error 1142`) kalo coba buka tabel dasar langsung:

| peran | role / akun | view yg diakses | perlindungan data pribadi |
| --- | --- | --- | --- |
| admin toko | `r_admin_pinktech_047` / `admin_pinktech_047` | `v_admin_pelanggan`, `v_admin_pesanan` | boleh liat kontak pelanggan (`email`, `no_wa`, `alamat`) buat konfirmasi pesanan |
| petugas gudang | `r_gudang_pinktech_047` / `gudang_pinktech_047` | `v_gudang_pengiriman`, `v_gudang_stok_menipis` (`with check option`) | nyembunyiin `email_pelanggan`, `no_wa_pelanggan`, `alamat_pelanggan`, `harga_produk`, sama `pembayaran` |
| manajer / pemilik | `r_manajer_pinktech_047` / `manajer_pinktech_047` | `v_manajer_omzet_harian`, `v_gudang_stok_menipis` | nyembunyiin semua data pribadi pelanggan sama rincian nota |

---

## Perubahan dan Penambahan Pasca-UTS (Pertemuan 9–16)

- **p9–p12 (kueri analitis):** ngejawab semua `ki-01` sampe `ki-06` pake agregasi & `with rollup` (`p09_agregasi_25430047.sql`), `inner`/`left`/`self join` (`p10_join_25430047.sql`), subquery & operasi himpunan (`p11_subquery_25430047.sql`), sama cte, `with recursive`, dan window function `dense_rank`/`sum() over`/`lag` (`p12_cte_window_25430047.sql`).
- **p13 (keamanan & privasi):** nambahin 5 view per peran (`p13_view_25430047.sql`, termasuk `with check option` di `v_gudang_stok_menipis`) sama 3 role/akun tanpa password asli (`p13_role_25430047.sql`).
- **p14 (transaksi acid & utang desain):** lunasin utang desain `ab-04` (pesanan cuma diproses abis bayar berhasil) sama `ab-06` (batas total item lintas baris `p + 2 = 5` & cek stok atomik) di `p14_transaksi_25430047.sql`.
- **p15 (kualitas data):** nambahin tabel penampung `pelanggan_impor` & `pelanggan_bersih` buat bersihin 10 baris kotor termasuk nangkep no wa dummy `080000000000` yg lolos constraint (`p15_kualitas_25430047.sql`, `p15_audit_kualitas_25430047.md`).
- **p16 (serah terima uas):** nyusun paket final `install_uas_25430047.sql`, `kamus_data_25430047.md`, `p16_uas_25430047.md`, sama `README.md` final.
