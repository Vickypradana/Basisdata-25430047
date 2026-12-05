-- Gabungan Instalasi Bersih UAS PinkTech khusus 1x Impor di phpMyAdmin
-- Menggabungkan: p05_ddl_25430047.sql + p06_data_25430047.sql + p13_view_25430047.sql + p15_kualitas_25430047.sql
USE toko_daring_pinktech_47;
SET FOREIGN_KEY_CHECKS = 0;
USE toko_daring_pinktech_47 ;

DROP TABLE IF EXISTS pengiriman;
DROP TABLE IF EXISTS pembayaran;
DROP TABLE IF EXISTS detail_pesanan;
DROP TABLE IF EXISTS pesanan;
DROP TABLE IF EXISTS produk;
DROP TABLE IF EXISTS kategori;
DROP TABLE IF EXISTS pelanggan;

CREATE TABLE pelanggan (
    id_pelanggan INT AUTO_INCREMENT,
    nama_pelanggan VARCHAR(100) NOT NULL,
    email_pelanggan VARCHAR(100) NOT NULL,
    no_wa_pelanggan VARCHAR(20),
    alamat_pelanggan TEXT,

    CONSTRAINT pk_pelanggan
        PRIMARY KEY (id_pelanggan),

    CONSTRAINT uq_pelanggan_email
        UNIQUE (email_pelanggan)
) ENGINE=InnoDB;

CREATE TABLE kategori (
    kode_kategori VARCHAR(10),
    nama_kategori VARCHAR(50) NOT NULL,
    deskripsi_kategori TEXT,

    CONSTRAINT pk_kategori
        PRIMARY KEY (kode_kategori),

    CONSTRAINT uq_kategori_nama
        UNIQUE (nama_kategori)
) ENGINE=InnoDB;

CREATE TABLE produk (
    kode_produk VARCHAR(20),
    kode_kategori VARCHAR(10) NOT NULL,
    nama_produk VARCHAR(100) NOT NULL,
    harga_produk DECIMAL(12,2) NOT NULL,
    stok_produk INT NOT NULL,
    deskripsi TEXT,

    CONSTRAINT pk_produk
        PRIMARY KEY (kode_produk),

    -- AB-03: Harga produk tidak boleh negatif.
    CONSTRAINT ck_produk_harga
        CHECK (harga_produk >= 0),

    -- AB-03: Stok produk tidak boleh negatif.
    CONSTRAINT ck_produk_stok
        CHECK (stok_produk >= 0),

    CONSTRAINT fk_produk_kategori
        FOREIGN KEY (kode_kategori)
        REFERENCES kategori (kode_kategori)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE pesanan (
    id_pesanan INT AUTO_INCREMENT,
    tanggal_pesanan DATETIME NOT NULL,
    id_pelanggan INT NOT NULL,
    alamat_pengiriman TEXT NOT NULL,
    ongkir_pesanan DECIMAL(12,2) NOT NULL DEFAULT 0,
    total_pesanan DECIMAL(12,2) NOT NULL DEFAULT 0,
    status_pesanan VARCHAR(30) NOT NULL DEFAULT 'menunggu_pembayaran',

    CONSTRAINT pk_pesanan
        PRIMARY KEY (id_pesanan),

    -- AB-02: Nilai biaya tidak boleh negatif.
    CONSTRAINT ck_pesanan_biaya
        CHECK (ongkir_pesanan >= 0 AND total_pesanan >= 0),

    CONSTRAINT fk_pesanan_pelanggan
        FOREIGN KEY (id_pelanggan)
        REFERENCES pelanggan (id_pelanggan)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE detail_pesanan (
    id_detail_pesanan INT AUTO_INCREMENT,
    id_pesanan INT NOT NULL,
    kode_produk VARCHAR(20) NOT NULL,
    jumlah_produk INT NOT NULL,
    harga_saat_pesanan DECIMAL(12,2) NOT NULL,
    subtotal_detail DECIMAL(12,2)
        GENERATED ALWAYS AS (jumlah_produk * harga_saat_pesanan) STORED,

    CONSTRAINT pk_detail_pesanan
        PRIMARY KEY (id_detail_pesanan),

    CONSTRAINT ck_detail_jumlah
        CHECK (jumlah_produk > 0 AND jumlah_produk <= 5),

    CONSTRAINT ck_detail_harga
        CHECK (harga_saat_pesanan >= 0 ),

    CONSTRAINT fk_detail_pesanan
        FOREIGN KEY (id_pesanan)
        REFERENCES pesanan (id_pesanan)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT fk_detail_produk
        FOREIGN KEY (kode_produk)
        REFERENCES produk (kode_produk)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- AB-06: Batas maksimal P+2 = 5 item per transaksi.
-- Jika batas berlaku pada total item dalam satu pesanan,
-- CHECK tidak dapat menghitung beberapa baris detail.
-- Penegakan aturan total item dicatat untuk Modul 14.

CREATE TABLE pembayaran (
    id_pembayaran INT AUTO_INCREMENT,
    id_pesanan INT NOT NULL,
    tanggal_pembayaran DATETIME,
    metode_pembayaran VARCHAR(30) NOT NULL,
    jumlah_pembayaran DECIMAL(12,2) NOT NULL,
    status_pembayaran VARCHAR(30) NOT NULL DEFAULT 'menunggu',

    CONSTRAINT pk_pembayaran
        PRIMARY KEY (id_pembayaran),

    CONSTRAINT ck_pembayaran_jumlah
        CHECK (jumlah_pembayaran >= 0),

    CONSTRAINT fk_pembayaran_pesanan
        FOREIGN KEY (id_pesanan)
        REFERENCES pesanan (id_pesanan)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE pengiriman (
    id_pengiriman INT AUTO_INCREMENT,
    id_pesanan INT NOT NULL,
    ekspedisi_pengiriman VARCHAR(50) NOT NULL,
    no_resi_pengiriman VARCHAR(100) NOT NULL,
    tanggal_pengiriman DATETIME,
    status_pengiriman VARCHAR(30) NOT NULL DEFAULT 'menunggu',

    CONSTRAINT pk_pengiriman
        PRIMARY KEY (id_pengiriman),

    CONSTRAINT uq_pengiriman_pesanan
        UNIQUE (id_pesanan),

    CONSTRAINT uq_pengiriman_resi
        UNIQUE (no_resi_pengiriman),

    CONSTRAINT fk_pengiriman_pesanan
        FOREIGN KEY (id_pesanan)
        REFERENCES pesanan (id_pesanan)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- AB-04: Pesanan hanya boleh diproses setelah pembayaran
-- berhasil dikonfirmasi.
-- Penegakan alur status memerlukan logika proses bisnis,
-- bukan CHECK sederhana.
SET FOREIGN_KEY_CHECKS = 1;
-- Data awal proyek PinkTech - Milestone Proyek 6
-- NIM: 25430047 | Parameter P = 3 | Target minimal 30 pesanan
-- Data transaksi tersebar pada 5 tanggal: 1-5 Oktober 2026
USE toko_daring_pinktech_47;
SET NAMES utf8mb4;

-- 1. Pelanggan (5 baris)
INSERT INTO pelanggan (id_pelanggan, nama_pelanggan, email_pelanggan, no_wa_pelanggan, alamat_pelanggan) VALUES
(1, 'arep', 'arepp_99@example.com', '081234560001', 'Metro, Lampung'),
(2, 'nia Ramadhani', 'niaaa_R@example.com', '081234560002', 'Bandar Lampung, Lampung'),
(3, 'regina', 'gina_gin@example.com', '081234560003', 'Pringsewu, Lampung'),
(4, 'galeh Saputra', 'galeh_saput@example.com', '081234560004', 'Metro, Lampung'),
(5, 'alwann', 'alwanm0@example.com', '081234560005', 'Lampung Timur, Lampung');

-- 2. Kategori (5 baris)
INSERT INTO kategori (kode_kategori, nama_kategori, deskripsi_kategori) VALUES
('LAP', 'Laptop', 'Laptop untuk kebutuhan kerja, kuliah, dan produktivitas.'),
('PC', 'Komputer dan PC', 'Komputer desktop dan komponen komputer.'),
('MON', 'Monitor', 'Monitor untuk kerja, belajar, dan hiburan.'),
('STR', 'Storage dan Memori', 'SSD, hard disk, dan RAM.'),
('AKS', 'Aksesori', 'Perangkat pendukung komputer dan perangkat cetak.');

-- 3. Produk (11 baris)
INSERT INTO produk (kode_produk, kode_kategori, nama_produk, harga_produk, stok_produk, deskripsi) VALUES
('LAP-001', 'LAP', 'Lenovo LOQ 15', 14500000.00, 12, 'Laptop performa untuk produktivitas dan komputasi.'),
('LAP-002', 'LAP', 'ASUS Vivobook 14', 9200000.00, 18, 'Laptop ringkas untuk kuliah dan pekerjaan.'),
('PC-001', 'PC', 'PC Rakitan Ryzen 5', 8750000.00, 8, 'Komputer desktop untuk penggunaan umum.'),
('PC-002', 'PC', 'Mini PC Intel N100', 3850000.00, 10, 'Komputer mini hemat ruang.'),
('MON-001', 'MON', 'Monitor IPS 24 inci', 1850000.00, 20, 'Monitor IPS resolusi Full HD.'),
('MON-002', 'MON', 'Monitor Gaming 27 inci', 3250000.00, 9, 'Monitor 27 inci dengan refresh rate tinggi.'),
('STR-001', 'STR', 'SSD NVMe 1 TB', 1250000.00, 25, 'SSD NVMe untuk penyimpanan cepat.'),
('STR-002', 'STR', 'RAM DDR4 16 GB', 650000.00, 30, 'Memori DDR4 16 GB.'),
('AKS-001', 'AKS', 'Keyboard Mechanical', 475000.00, 22, 'Keyboard mechanical untuk mengetik.'),
('AKS-002', 'AKS', 'Mouse Wireless', 185000.00, 35, 'Mouse nirkabel untuk penggunaan harian.'),
('AKS-003', 'AKS', 'Printer Ink Tank', 2350000.00, 7, 'Printer dengan sistem tangki tinta.');

-- 4. Pesanan (30 baris, 5 tanggal berbeda)
INSERT INTO pesanan (id_pesanan, tanggal_pesanan, id_pelanggan, alamat_pengiriman, ongkir_pesanan, total_pesanan, status_pesanan) VALUES
(1, '2026-10-01 09:07:00', 1, 'Penerima: arep, Metro, Lampung', 18000.00, 29942500.00, 'diproses'),
(2, '2026-10-01 10:14:00', 2, 'Penerima: nia Ramadhani, Bandar Lampung, Lampung', 22000.00, 9140000.00, 'dikirim'),
(3, '2026-10-01 11:21:00', 3, 'Penerima: regina, Pringsewu, Lampung', 25000.00, 8173000.00, 'selesai'),
(4, '2026-10-01 12:28:00', 4, 'Penerima: galeh Saputra, Metro, Lampung', 30000.00, 9730000.00, 'diproses'),
(5, '2026-10-01 13:35:00', 5, 'Penerima: alwann, Lampung Timur, Lampung', 35000.00, 4109000.00, 'dikirim'),
(6, '2026-10-01 14:42:00', 1, 'Penerima: arep, Metro, Lampung', 18000.00, 3219000.00, 'selesai'),
(7, '2026-10-02 15:49:00', 2, 'Penerima: nia Ramadhani, Bandar Lampung, Lampung', 22000.00, 31935000.00, 'diproses'),
(8, '2026-10-02 16:56:00', 3, 'Penerima: regina, Pringsewu, Lampung', 25000.00, 5554000.00, 'dikirim'),
(9, '2026-10-02 09:03:00', 4, 'Penerima: galeh Saputra, Metro, Lampung', 30000.00, 8760000.00, 'selesai'),
(10, '2026-10-02 10:10:00', 5, 'Penerima: alwann, Lampung Timur, Lampung', 35000.00, 844950.00, 'diproses'),
(11, '2026-10-02 11:17:00', 1, 'Penerima: arep, Metro, Lampung', 18000.00, 9300900.00, 'dikirim'),
(12, '2026-10-02 12:24:00', 2, 'Penerima: nia Ramadhani, Bandar Lampung, Lampung', 22000.00, 17676000.00, 'selesai'),
(13, '2026-10-03 13:31:00', 3, 'Penerima: regina, Pringsewu, Lampung', 25000.00, 17630500.00, 'diproses'),
(14, '2026-10-03 14:38:00', 4, 'Penerima: galeh Saputra, Metro, Lampung', 30000.00, 4104000.00, 'dikirim'),
(15, '2026-10-03 15:45:00', 5, 'Penerima: alwann, Lampung Timur, Lampung', 35000.00, 19435000.00, 'selesai'),
(16, '2026-10-03 16:52:00', 1, 'Penerima: arep, Metro, Lampung', 18000.00, 3631250.00, 'diproses'),
(17, '2026-10-03 09:59:00', 2, 'Penerima: nia Ramadhani, Bandar Lampung, Lampung', 22000.00, 5041750.00, 'dikirim'),
(18, '2026-10-03 10:06:00', 3, 'Penerima: regina, Pringsewu, Lampung', 25000.00, 37079000.00, 'selesai'),
(19, '2026-10-04 11:13:00', 4, 'Penerima: galeh Saputra, Metro, Lampung', 30000.00, 9293500.00, 'diproses'),
(20, '2026-10-04 12:20:00', 5, 'Penerima: alwann, Lampung Timur, Lampung', 35000.00, 4400000.00, 'dikirim'),
(21, '2026-10-04 13:27:00', 1, 'Penerima: arep, Metro, Lampung', 18000.00, 1637900.00, 'selesai'),
(22, '2026-10-04 14:34:00', 2, 'Penerima: nia Ramadhani, Bandar Lampung, Lampung', 22000.00, 9125450.00, 'diproses'),
(23, '2026-10-04 15:41:00', 3, 'Penerima: regina, Pringsewu, Lampung', 25000.00, 29949500.00, 'dikirim'),
(24, '2026-10-04 16:48:00', 4, 'Penerima: galeh Saputra, Metro, Lampung', 30000.00, 9778500.00, 'selesai'),
(25, '2026-10-05 09:55:00', 5, 'Penerima: alwann, Lampung Timur, Lampung', 35000.00, 5903500.00, 'menunggu_pembayaran'),
(26, '2026-10-05 10:02:00', 1, 'Penerima: arep, Metro, Lampung', 18000.00, 9718000.00, 'menunggu_pembayaran'),
(27, '2026-10-05 11:09:00', 2, 'Penerima: nia Ramadhani, Bandar Lampung, Lampung', 22000.00, 7248500.00, 'menunggu_pembayaran'),
(28, '2026-10-05 12:16:00', 3, 'Penerima: regina, Pringsewu, Lampung', 25000.00, 2765250.00, 'dibatalkan'),
(29, '2026-10-05 13:23:00', 4, 'Penerima: galeh Saputra, Metro, Lampung', 30000.00, 31943000.00, 'dibatalkan'),
(30, '2026-10-05 14:30:00', 5, 'Penerima: alwann, Lampung Timur, Lampung', 35000.00, 7358500.00, 'dibatalkan');

-- 5. Detail pesanan (60 baris; subtotal_detail dihitung otomatis)
INSERT INTO detail_pesanan (id_pesanan, kode_produk, jumlah_produk, harga_saat_pesanan) VALUES
(1, 'LAP-001', 2, 14500000.00),
(1, 'MON-001', 1, 1850000.00),
(2, 'PC-001', 1, 8750000.00),
(2, 'STR-002', 1, 650000.00),
(3, 'MON-001', 2, 1850000.00),
(3, 'AKS-003', 2, 2350000.00),
(4, 'STR-001', 1, 1250000.00),
(4, 'PC-001', 1, 8750000.00),
(5, 'AKS-001', 2, 475000.00),
(5, 'MON-002', 1, 3250000.00),
(6, 'AKS-003', 1, 2350000.00),
(6, 'AKS-001', 2, 475000.00),
(7, 'LAP-002', 2, 9200000.00),
(7, 'LAP-001', 1, 14500000.00),
(8, 'PC-002', 1, 3850000.00),
(8, 'MON-001', 1, 1850000.00),
(9, 'MON-002', 2, 3250000.00),
(9, 'STR-001', 2, 1250000.00),
(10, 'STR-002', 1, 650000.00),
(10, 'AKS-002', 1, 185000.00),
(11, 'AKS-002', 2, 185000.00),
(11, 'LAP-002', 1, 9200000.00),
(12, 'LAP-001', 1, 14500000.00),
(12, 'MON-001', 2, 1850000.00),
(13, 'PC-001', 2, 8750000.00),
(13, 'STR-002', 1, 650000.00),
(14, 'MON-001', 1, 1850000.00),
(14, 'AKS-003', 1, 2350000.00),
(15, 'STR-001', 2, 1250000.00),
(15, 'PC-001', 2, 8750000.00),
(16, 'AKS-001', 1, 475000.00),
(16, 'MON-002', 1, 3250000.00),
(17, 'AKS-003', 2, 2350000.00),
(17, 'AKS-001', 1, 475000.00),
(18, 'LAP-002', 1, 9200000.00),
(18, 'LAP-001', 2, 14500000.00),
(19, 'PC-002', 2, 3850000.00),
(19, 'MON-001', 1, 1850000.00),
(20, 'MON-002', 1, 3250000.00),
(20, 'STR-001', 1, 1250000.00),
(21, 'STR-002', 2, 650000.00),
(21, 'AKS-002', 2, 185000.00),
(22, 'AKS-002', 1, 185000.00),
(22, 'LAP-002', 1, 9200000.00),
(23, 'LAP-001', 2, 14500000.00),
(23, 'MON-001', 1, 1850000.00),
(24, 'PC-001', 1, 8750000.00),
(24, 'STR-002', 2, 650000.00),
(25, 'MON-001', 2, 1850000.00),
(25, 'AKS-003', 1, 2350000.00),
(26, 'STR-001', 1, 1250000.00),
(26, 'PC-001', 1, 8750000.00),
(27, 'AKS-001', 2, 475000.00),
(27, 'MON-002', 2, 3250000.00),
(28, 'AKS-003', 1, 2350000.00),
(28, 'AKS-001', 1, 475000.00),
(29, 'LAP-002', 2, 9200000.00),
(29, 'LAP-001', 1, 14500000.00),
(30, 'PC-002', 1, 3850000.00),
(30, 'MON-001', 2, 1850000.00);

-- 6. Pembayaran (30 baris: 24 berhasil, 3 menunggu, 3 gagal)
INSERT INTO pembayaran (id_pesanan, tanggal_pembayaran, metode_pembayaran, jumlah_pembayaran, status_pembayaran) VALUES
(1, '2026-10-01 10:07:00', 'transfer_bank', 29942500.00, 'berhasil'),
(2, '2026-10-01 11:14:00', 'OVO', 9140000.00, 'berhasil'),
(3, '2026-10-01 12:21:00', 'DANA', 8173000.00, 'berhasil'),
(4, '2026-10-01 13:28:00', 'GoPay', 9730000.00, 'berhasil'),
(5, '2026-10-01 14:35:00', 'kartu_kredit', 4109000.00, 'berhasil'),
(6, '2026-10-01 15:42:00', 'COD', 3219000.00, 'berhasil'),
(7, '2026-10-02 16:49:00', 'transfer_bank', 31935000.00, 'berhasil'),
(8, '2026-10-02 17:56:00', 'OVO', 5554000.00, 'berhasil'),
(9, '2026-10-02 10:03:00', 'DANA', 8760000.00, 'berhasil'),
(10, '2026-10-02 11:10:00', 'GoPay', 844950.00, 'berhasil'),
(11, '2026-10-02 12:17:00', 'kartu_kredit', 9300900.00, 'berhasil'),
(12, '2026-10-02 13:24:00', 'COD', 17676000.00, 'berhasil'),
(13, '2026-10-03 14:31:00', 'transfer_bank', 17630500.00, 'berhasil'),
(14, '2026-10-03 15:38:00', 'OVO', 4104000.00, 'berhasil'),
(15, '2026-10-03 16:45:00', 'DANA', 19435000.00, 'berhasil'),
(16, '2026-10-03 17:52:00', 'GoPay', 3631250.00, 'berhasil'),
(17, '2026-10-03 10:59:00', 'kartu_kredit', 5041750.00, 'berhasil'),
(18, '2026-10-03 11:06:00', 'COD', 37079000.00, 'berhasil'),
(19, '2026-10-04 12:13:00', 'transfer_bank', 9293500.00, 'berhasil'),
(20, '2026-10-04 13:20:00', 'OVO', 4400000.00, 'berhasil'),
(21, '2026-10-04 14:27:00', 'DANA', 1637900.00, 'berhasil'),
(22, '2026-10-04 15:34:00', 'GoPay', 9125450.00, 'berhasil'),
(23, '2026-10-04 16:41:00', 'kartu_kredit', 29949500.00, 'berhasil'),
(24, '2026-10-04 17:48:00', 'COD', 9778500.00, 'berhasil'),
(25, '2026-10-05 11:55:00', 'transfer_bank', 5903500.00, 'menunggu'),
(26, '2026-10-05 12:02:00', 'OVO', 9718000.00, 'menunggu'),
(27, '2026-10-05 13:09:00', 'DANA', 7248500.00, 'menunggu'),
(28, '2026-10-05 14:16:00', 'GoPay', 2765250.00, 'gagal'),
(29, '2026-10-05 15:23:00', 'kartu_kredit', 31943000.00, 'gagal'),
(30, '2026-10-05 16:30:00', 'COD', 7358500.00, 'gagal');

-- 7. Pengiriman hanya untuk 24 pesanan dengan pembayaran berhasil
INSERT INTO pengiriman (id_pesanan, ekspedisi_pengiriman, no_resi_pengiriman, tanggal_pengiriman, status_pengiriman) VALUES
(1, 'JNE', 'PTK000001ID', '2026-10-02 09:07:00', 'diproses'),
(2, 'J&T', 'PTK000002ID', '2026-10-02 10:14:00', 'dikirim'),
(3, 'JNE', 'PTK000003ID', '2026-10-02 11:21:00', 'diterima'),
(4, 'J&T', 'PTK000004ID', '2026-10-02 12:28:00', 'diproses'),
(5, 'JNE', 'PTK000005ID', '2026-10-02 13:35:00', 'dikirim'),
(6, 'J&T', 'PTK000006ID', '2026-10-02 14:42:00', 'diterima'),
(7, 'JNE', 'PTK000007ID', '2026-10-03 15:49:00', 'diproses'),
(8, 'J&T', 'PTK000008ID', '2026-10-03 16:56:00', 'dikirim'),
(9, 'JNE', 'PTK000009ID', '2026-10-03 09:03:00', 'diterima'),
(10, 'J&T', 'PTK000010ID', '2026-10-03 10:10:00', 'diproses'),
(11, 'JNE', 'PTK000011ID', '2026-10-03 11:17:00', 'dikirim'),
(12, 'J&T', 'PTK000012ID', '2026-10-03 12:24:00', 'diterima'),
(13, 'JNE', 'PTK000013ID', '2026-10-04 13:31:00', 'diproses'),
(14, 'J&T', 'PTK000014ID', '2026-10-04 14:38:00', 'dikirim'),
(15, 'JNE', 'PTK000015ID', '2026-10-04 15:45:00', 'diterima'),
(16, 'J&T', 'PTK000016ID', '2026-10-04 16:52:00', 'diproses'),
(17, 'JNE', 'PTK000017ID', '2026-10-04 09:59:00', 'dikirim'),
(18, 'J&T', 'PTK000018ID', '2026-10-04 10:06:00', 'diterima'),
(19, 'JNE', 'PTK000019ID', '2026-10-05 11:13:00', 'diproses'),
(20, 'J&T', 'PTK000020ID', '2026-10-05 12:20:00', 'dikirim'),
(21, 'JNE', 'PTK000021ID', '2026-10-05 13:27:00', 'diterima'),
(22, 'J&T', 'PTK000022ID', '2026-10-05 14:34:00', 'diproses'),
(23, 'JNE', 'PTK000023ID', '2026-10-05 15:41:00', 'dikirim'),
(24, 'J&T', 'PTK000024ID', '2026-10-05 16:48:00', 'diterima');

-- Catatan: jumlah item tiap pesanan pada data ini tidak melebihi 5.
-- Pesanan belum/gagal dibayar tidak dibuatkan data pengiriman.
-- Harga saat pesanan disimpan pada detail_pesanan.
-- DDL belum menegakkan batas total item lintas baris dan alur status pembayaran;
-- kedua keterbatasan tersebut perlu dicatat dalam skenario uji sebagai utang desain Modul 14.

USE toko_daring_pinktech_47;


-- 1. Peran: Admin Toko (PB-01, PB-02, PB-03)
--    Berhak melihat data pribadi pelanggan (email, no_wa, alamat)
--    untuk keperluan konfirmasi pesanan & layanan pelanggan.

CREATE OR REPLACE VIEW v_admin_pelanggan AS
SELECT id_pelanggan, nama_pelanggan, email_pelanggan, no_wa_pelanggan, alamat_pelanggan
FROM pelanggan;

CREATE OR REPLACE VIEW v_admin_pesanan AS
SELECT ps.id_pesanan,
       ps.tanggal_pesanan,
       pl.nama_pelanggan,
       ps.total_pesanan,
       ps.status_pesanan,
       pb.metode_pembayaran,
       pb.status_pembayaran
FROM pesanan ps
JOIN pelanggan pl ON pl.id_pelanggan = ps.id_pelanggan
LEFT JOIN pembayaran pb ON pb.id_pesanan = ps.id_pesanan;


-- 2. Peran: Petugas Gudang (PB-04, KI-03)
--    Hanya melihat data pengiriman + nama/alamat kirim;
--    MENYEMBUNYIKAN email_pelanggan, no_wa_pelanggan, alamat_pelanggan,
--    harga_produk, dan data pembayaran.

CREATE OR REPLACE VIEW v_gudang_pengiriman AS
SELECT pg.id_pengiriman,
       ps.id_pesanan,
       pl.nama_pelanggan,
       ps.alamat_pengiriman,
       pg.ekspedisi_pengiriman,
       pg.no_resi_pengiriman,
       pg.status_pengiriman
FROM pengiriman pg
JOIN pesanan ps ON ps.id_pesanan = pg.id_pesanan
JOIN pelanggan pl ON pl.id_pelanggan = ps.id_pelanggan;

-- View dengan WITH CHECK OPTION: hanya produk dengan stok < 10 (KI-03)
CREATE OR REPLACE VIEW v_gudang_stok_menipis AS
SELECT kode_produk, nama_produk, stok_produk
FROM produk
WHERE stok_produk < 10
WITH CHECK OPTION;


-- 3. Peran: Manajer / Pemilik Toko (PB-05, KI-01)
--    Hanya melihat ringkasan omzet harian;
--    MENYEMBUNYIKAN seluruh data pribadi pelanggan dan rincian pesanan.

CREATE OR REPLACE VIEW v_manajer_omzet_harian AS
SELECT DATE(tanggal_pesanan) AS tanggal,
       COUNT(*) AS jumlah_pesanan,
       SUM(total_pesanan) AS total_omzet
FROM pesanan
WHERE status_pesanan <> 'dibatalkan'
GROUP BY DATE(tanggal_pesanan);


-- Uji WITH CHECK OPTION (jalankan sebagai mhs_47)
-- Harapan: ditolak dengan ERROR 1369 CHECK OPTION failed

-- UPDATE v_gudang_stok_menipis
-- SET stok_produk = 50
-- WHERE kode_produk = 'AKS-003';



USE toko_daring_pinktech_47;


-- 1. Buat & Isi Tabel Penampung Kotor (pelanggan_impor: 10 baris)
--    Mencakup 5 dimensi: Kelengkapan, Validitas, Keunikan, Konsistensi, Akurasi
--    (Baris 7 berisi no_wa dummy '080000000000' yang LOLOS constraint tabel utama
--     tapi salah secara bisnis dan hanya tertangkap audit!)

DROP TABLE IF EXISTS pelanggan_bersih;
DROP TABLE IF EXISTS pelanggan_impor;

CREATE TABLE pelanggan_impor (
    baris INT NOT NULL,
    nama VARCHAR(100),
    email VARCHAR(100),
    no_wa VARCHAR(30),
    alamat VARCHAR(150)
) ENGINE=InnoDB;

INSERT INTO pelanggan_impor (baris, nama, email, no_wa, alamat) VALUES
(1,  'dina putri',       'Dina.Putri@Example.COM', '+6281234561101', 'metro, lampung'),
(2,  'faisal hakim',     'faisal_h@example.com',   '81234561102',    'BDL'),
(3,  'tari lestari',     'tari.l@example.com',     '0812-3456-1103', 'pringsewu'),
(4,  'arep duplikat',    'arepp_99@example.com',   '081234560001',   'Metro, Lampung'),
(5,  '   ',              'tanpanama@example.com',  '081234561105',   'Metro, Lampung'),
(6,  'reza mahendra',    'reza.m@example.com',     NULL,             'lampung timur'),
(7,  'maya sari',        'maya.sari@example.com',  '080000000000',   'BANDAR  LAMPUNG'),
(8,  'budi santoso',     'budi.santoso.mail',      '081234561108',   'Metro, Lampung'),
(9,  'dina putri',       'dina.putri@example.com', '081234561101',   'Metro, Lampung'),
(10, 'yusuf kurniawan',  'Yusuf.K@Example.com',    '+628134561110',  'bandar lampung, lampung');


-- 2. Profil Kualitas Awal (Sebelum Pembersihan)

SELECT 'nama kosong (kelengkapan)' AS masalah, COUNT(*) AS jumlah
FROM pelanggan_impor WHERE TRIM(nama) = ''
UNION ALL SELECT 'email tidak valid (validitas)', COUNT(*)
FROM pelanggan_impor WHERE LOWER(TRIM(email)) NOT REGEXP '^[a-z0-9._%+-]+@[a-z0-9.-]+\\.[a-z]{2,}$'
UNION ALL SELECT 'email sudah terdaftar (keunikan)', COUNT(*)
FROM pelanggan_impor i JOIN pelanggan p ON LOWER(p.email_pelanggan) = LOWER(TRIM(i.email))
UNION ALL SELECT 'email ganda dalam berkas (keunikan)', COUNT(*)
FROM (
    SELECT LOWER(TRIM(email)) AS email_bersih
    FROM pelanggan_impor
    GROUP BY email_bersih
    HAVING COUNT(*) > 1
) AS dup
UNION ALL SELECT 'no WA tidak baku (validitas)', COUNT(*)
FROM pelanggan_impor WHERE no_wa IS NULL OR no_wa NOT REGEXP '^08[0-9]{8,11}$'
UNION ALL SELECT 'no WA dummy/palsu lolos constraint (akurasi)', COUNT(*)
FROM pelanggan_impor WHERE REGEXP_REPLACE(no_wa, '[^0-9]', '') REGEXP '^080{8,}$';


-- 3. Pembersihan di Tabel Penampung (pelanggan_bersih)

CREATE TABLE pelanggan_bersih AS
SELECT baris,
  CONCAT(UPPER(LEFT(TRIM(nama), 1)), LOWER(SUBSTRING(TRIM(nama), 2))) AS nama_pelanggan,
  LOWER(TRIM(email)) AS email_pelanggan,
  CASE
      WHEN REGEXP_REPLACE(no_wa, '[^0-9]', '') REGEXP '^080{8,}$' THEN NULL
      WHEN REGEXP_REPLACE(no_wa, '[^0-9]', '') REGEXP '^628[0-9]{7,10}$'
           THEN CONCAT('0', SUBSTRING(REGEXP_REPLACE(no_wa, '[^0-9]', ''), 3))
      WHEN REGEXP_REPLACE(no_wa, '[^0-9]', '') REGEXP '^8[0-9]{8,11}$'
           THEN CONCAT('0', REGEXP_REPLACE(no_wa, '[^0-9]', ''))
      WHEN REGEXP_REPLACE(no_wa, '[^0-9]', '') REGEXP '^08[0-9]{8,11}$'
           THEN REGEXP_REPLACE(no_wa, '[^0-9]', '')
  END AS no_wa_pelanggan,
  CASE
      WHEN UPPER(REGEXP_REPLACE(TRIM(alamat), ' +', ' ')) IN ('METRO', 'METRO, LAMPUNG')
           THEN 'Metro, Lampung'
      WHEN UPPER(REGEXP_REPLACE(TRIM(alamat), ' +', ' ')) IN ('BDL', 'BANDAR LAMPUNG', 'BANDAR LAMPUNG, LAMPUNG')
           THEN 'Bandar Lampung, Lampung'
      WHEN UPPER(REGEXP_REPLACE(TRIM(alamat), ' +', ' ')) IN ('PRINGSEWU', 'PRINGSEWU, LAMPUNG')
           THEN 'Pringsewu, Lampung'
      WHEN UPPER(REGEXP_REPLACE(TRIM(alamat), ' +', ' ')) IN ('LAMPUNG TIMUR', 'LAMPUNG TIMUR, LAMPUNG')
           THEN 'Lampung Timur, Lampung'
      ELSE TRIM(alamat)
  END AS alamat_pelanggan
FROM pelanggan_impor;

SELECT * FROM pelanggan_bersih ORDER BY baris;


-- 4. Pemindahan Data Bersih ke Tabel Utama pelanggan (6 baris lolos)

INSERT INTO pelanggan (nama_pelanggan, email_pelanggan, no_wa_pelanggan, alamat_pelanggan)
SELECT k.nama_pelanggan, k.email_pelanggan, k.no_wa_pelanggan, k.alamat_pelanggan
FROM (
    SELECT b.*,
           ROW_NUMBER() OVER (PARTITION BY b.email_pelanggan ORDER BY b.baris) AS urut
    FROM pelanggan_bersih b
    WHERE b.nama_pelanggan <> ''
      AND b.email_pelanggan REGEXP '^[a-z0-9._%+-]+@[a-z0-9.-]+\\.[a-z]{2,}$'
      AND NOT EXISTS (
          SELECT 1 FROM pelanggan p WHERE LOWER(p.email_pelanggan) = b.email_pelanggan
      )
) AS k
WHERE k.urut = 1;

-- Cek 6 pelanggan baru yang berhasil masuk
SELECT * FROM pelanggan WHERE id_pelanggan > 5 ORDER BY id_pelanggan;

-- Daftar 4 baris yang ditolak
SELECT b.baris, b.nama_pelanggan, b.email_pelanggan, b.no_wa_pelanggan,
       CASE
           WHEN b.nama_pelanggan = '' THEN 'nama kosong'
           WHEN b.email_pelanggan NOT REGEXP '^[a-z0-9._%+-]+@[a-z0-9.-]+\\.[a-z]{2,}$' THEN 'format email tidak valid'
           WHEN b.baris = 4 THEN 'email sudah terdaftar di tabel pelanggan'
           ELSE 'email ganda di dalam berkas impor'
       END AS alasan_ditolak
FROM pelanggan_bersih b
WHERE b.baris IN (4, 5, 8, 9)
ORDER BY b.baris;


-- 5. Pengukuran Ulang Kualitas Sesudah Pembersihan

SELECT 'nama kosong' AS masalah, COUNT(*) AS jumlah FROM pelanggan WHERE id_pelanggan > 5 AND TRIM(nama_pelanggan) = ''
UNION ALL SELECT 'email tidak valid', COUNT(*) FROM pelanggan WHERE id_pelanggan > 5 AND email_pelanggan NOT REGEXP '^[a-z0-9._%+-]+@[a-z0-9.-]+\\.[a-z]{2,}$'
UNION ALL SELECT 'no WA salah format / dummy', COUNT(*) FROM pelanggan WHERE id_pelanggan > 5 AND no_wa_pelanggan IS NOT NULL AND (no_wa_pelanggan NOT REGEXP '^08[0-9]{8,11}$' OR no_wa_pelanggan REGEXP '^080{8,}$')
UNION ALL SELECT 'no WA kosong (diterima NULL)', COUNT(*) FROM pelanggan WHERE id_pelanggan > 5 AND no_wa_pelanggan IS NULL;

