# Kamus Data Final — Toko Daring PinkTech

- **Nama:** Vicky Pradana (`25430047`) | **Kelas:** B | **Parameter:** `P = 3`
- **Basis Data:** `toko_daring_pinktech_47` (InnoDB, `utf8mb4`)
- **Sinkron dengan:** `p05_ddl_25430047.sql`, `p13_view_25430047.sql`, `p15_kualitas_25430047.sql`

---

## 1. Tabel Utama (7 Tabel)

### 1.1 `pelanggan`
| Kolom | Tipe & Constraint | Data Pribadi? | Penanggung Jawab | Keterangan |
| --- | --- | --- | --- | --- |
| `id_pelanggan` | `INT AUTO_INCREMENT PRIMARY KEY` | Tidak | Sistem / Admin | ID unik pelanggan |
| `nama_pelanggan` | `VARCHAR(100) NOT NULL` | Ya | Admin Toko | Nama lengkap pelanggan |
| `email_pelanggan` | `VARCHAR(100) NOT NULL UNIQUE` | Ya | Admin Toko | Email unik pelanggan (validasi format di M15) |
| `no_wa_pelanggan` | `VARCHAR(20) NULL` | Ya | Admin Toko | Nomor WhatsApp baku `08...` atau `NULL` (UU PDP) |
| `alamat_pelanggan` | `TEXT NULL` | Ya | Admin Toko | Alamat domisili pelanggan (`Kota, Lampung`) |

### 1.2 `kategori`
| Kolom | Tipe & Constraint | Data Pribadi? | Penanggung Jawab | Keterangan |
| --- | --- | --- | --- | --- |
| `kode_kategori` | `VARCHAR(10) PRIMARY KEY` | Tidak | Admin Toko | Kode kategori (`LAP`, `PC`, `MON`, `STR`, `AKS`) |
| `nama_kategori` | `VARCHAR(50) NOT NULL UNIQUE` | Tidak | Admin Toko | Nama kategori produk |
| `deskripsi_kategori` | `TEXT NULL` | Tidak | Admin Toko | Keterangan singkat kategori |

### 1.3 `produk`
| Kolom | Tipe & Constraint | Data Pribadi? | Penanggung Jawab | Keterangan |
| --- | --- | --- | --- | --- |
| `kode_produk` | `VARCHAR(20) PRIMARY KEY` | Tidak | Admin Toko | Kode unik produk (`LAP-001`, dst.) |
| `kode_kategori` | `VARCHAR(10) NOT NULL FK -> kategori` | Tidak | Admin Toko | Referensi kategori (`ON UPDATE CASCADE, ON DELETE RESTRICT`) |
| `nama_produk` | `VARCHAR(100) NOT NULL` | Tidak | Admin Toko | Nama produk teknologi |
| `harga_produk` | `DECIMAL(12,2) NOT NULL CHECK (>= 0)` | Tidak | Admin Toko | Harga jual produk (AB-03) |
| `stok_produk` | `INT NOT NULL CHECK (>= 0)` | Tidak | Petugas Gudang | Jumlah stok tersedia (AB-03) |
| `deskripsi` | `TEXT NULL` | Tidak | Admin Toko | Spesifikasi singkat produk |

### 1.4 `pesanan`
| Kolom | Tipe & Constraint | Data Pribadi? | Penanggung Jawab | Keterangan |
| --- | --- | --- | --- | --- |
| `id_pesanan` | `INT AUTO_INCREMENT PRIMARY KEY` | Tidak | Sistem / Admin | Nomor unik pesanan (AB-02) |
| `tanggal_pesanan` | `DATETIME NOT NULL` | Tidak | Sistem / Admin | Waktu transaksi pesanan dibuat |
| `id_pelanggan` | `INT NOT NULL FK -> pelanggan` | Tidak | Admin Toko | Pelanggan pemesan (AB-01) |
| `alamat_pengiriman` | `TEXT NOT NULL` | Ya | Admin / Gudang | Alamat tujuan kirim paket (khusus label kirim) |
| `ongkir_pesanan` | `DECIMAL(12,2) NOT NULL DEFAULT 0 CHECK (>= 0)` | Tidak | Admin Toko | Biaya ongkos kirim |
| `total_pesanan` | `DECIMAL(12,2) NOT NULL DEFAULT 0 CHECK (>= 0)` | Tidak | Sistem / Admin | Total tagihan pesanan |
| `status_pesanan` | `VARCHAR(30) NOT NULL DEFAULT 'menunggu_pembayaran'` | Tidak | Admin Toko | Status: `menunggu_pembayaran`, `diproses`, `dikirim`, `selesai`, `dibatalkan` (AB-04 ditegakkan di transaksi M14) |

### 1.5 `detail_pesanan`
| Kolom | Tipe & Constraint | Data Pribadi? | Penanggung Jawab | Keterangan |
| --- | --- | --- | --- | --- |
| `id_detail_pesanan` | `INT AUTO_INCREMENT PRIMARY KEY` | Tidak | Sistem | ID unik baris detail |
| `id_pesanan` | `INT NOT NULL FK -> pesanan (ON DELETE CASCADE)` | Tidak | Sistem | Referensi header pesanan |
| `kode_produk` | `VARCHAR(20) NOT NULL FK -> produk` | Tidak | Admin Toko | Produk yang dibeli |
| `jumlah_produk` | `INT NOT NULL CHECK (> 0 AND <= 5)` | Tidak | Admin Toko | Qty per baris (batas total lintas baris `P+2 = 5` ditegakkan di transaksi M14 / AB-06) |
| `harga_saat_pesanan` | `DECIMAL(12,2) NOT NULL CHECK (>= 0)` | Tidak | Sistem | Snapshot harga saat transaksi (AB-05) |
| `subtotal_detail` | `DECIMAL(12,2) GENERATED ALWAYS AS (jumlah_produk * harga_saat_pesanan) STORED` | Tidak | Sistem | Subtotal otomatis per baris |

### 1.6 `pembayaran`
| Kolom | Tipe & Constraint | Data Pribadi? | Penanggung Jawab | Keterangan |
| --- | --- | --- | --- | --- |
| `id_pembayaran` | `INT AUTO_INCREMENT PRIMARY KEY` | Tidak | Sistem | ID unik pembayaran |
| `id_pesanan` | `INT NOT NULL FK -> pesanan` | Tidak | Admin Toko | Referensi pesanan (AB-07) |
| `tanggal_pembayaran` | `DATETIME NULL` | Tidak | Sistem | Waktu konfirmasi pembayaran |
| `metode_pembayaran` | `VARCHAR(30) NOT NULL` | Tidak | Admin Toko | Metode bayar (`QRIS`, `Transfer Bank`, `OVO`, `GoPay`, `DANA`, `COD`, dll.) |
| `jumlah_pembayaran` | `DECIMAL(12,2) NOT NULL CHECK (>= 0)` | Tidak | Admin Toko | Nominal pembayaran |
| `status_pembayaran` | `VARCHAR(30) NOT NULL DEFAULT 'menunggu'` | Tidak | Admin Toko | Status: `menunggu`, `berhasil`, `gagal` |

### 1.7 `pengiriman`
| Kolom | Tipe & Constraint | Data Pribadi? | Penanggung Jawab | Keterangan |
| --- | --- | --- | --- | --- |
| `id_pengiriman` | `INT AUTO_INCREMENT PRIMARY KEY` | Tidak | Petugas Gudang | ID unik pengiriman |
| `id_pesanan` | `INT NOT NULL FK -> pesanan` | Tidak | Petugas Gudang | Pesanan yang dikirim (AB-08) |
| `ekspedisi_pengiriman` | `VARCHAR(50) NOT NULL` | Tidak | Petugas Gudang | Jasa ekspedisi (`JNE`, `J&T`) |
| `no_resi_pengiriman` | `VARCHAR(100) NOT NULL` | Tidak | Petugas Gudang | Nomor resi pelacakan (AB-08) |
| `tanggal_pengiriman` | `DATETIME NULL` | Tidak | Petugas Gudang | Waktu paket diserahkan ke kurir |
| `status_pengiriman` | `VARCHAR(30) NOT NULL DEFAULT 'menunggu'` | Tidak | Petugas Gudang | Status: `menunggu`, `diproses`, `dikirim`, `diterima` |

---

## 2. Tabel Penampung Kualitas Data (Modul 15)

- `pelanggan_impor`: tabel penampung longgar (`baris, nama, email, no_wa, alamat`) tanpa constraint untuk menampung 10 baris impor kotor sebelum validasi.
- `pelanggan_bersih`: hasil transformasi dan pembersihan dari `pelanggan_impor` sebelum dipindahkan ke `pelanggan`.

---

## 3. View per Peran (Modul 13)

| View | Peran yang Berhak | Keterangan & Perlindungan Data Pribadi |
| --- | --- | --- |
| `v_admin_pelanggan` | `r_admin_pinktech_047` | Data lengkap pelanggan untuk layanan & konfirmasi pesanan |
| `v_admin_pesanan` | `r_admin_pinktech_047` | Ringkasan pesanan + status pembayaran |
| `v_gudang_pengiriman` | `r_gudang_pinktech_047` | Data resi, ekspedisi, nama & alamat kirim (**sembunyikan email, no WA, harga, pembayaran**) |
| `v_gudang_stok_menipis` | `r_gudang_pinktech_047`, `r_manajer_pinktech_047` | Produk `stok_produk < 10` dengan **`WITH CHECK OPTION`** (**sembunyikan harga**) |
| `v_manajer_omzet_harian` | `r_manajer_pinktech_047` | Rekap jumlah pesanan & omzet harian non-batal (**sembunyikan seluruh data pribadi**) |
