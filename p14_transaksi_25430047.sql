-- Modul 14: Milestone Proyek 14 — Transaksi Bisnis Utama PinkTech
-- Nama      : Vicky Pradana (25430047) | Parameter P = 3 (maks item = P + 2 = 5)
-- Database  : toko_daring_pinktech_47
-- Jalankan sebagai akun mhs_47 (1 skenario = 1 kotak SQL di phpMyAdmin)
--
-- Pelunasan Utang Desain (Modul 5-6):
--   1. AB-04: Pesanan hanya boleh diubah ke 'diproses' setelah pembayaran berstatus 'berhasil'.
--   2. AB-06: Total jumlah produk lintas baris detail dalam 1 pesanan tidak boleh > 5 (P+2)
--             dan tidak boleh melebihi stok_produk yang tersedia.

USE toko_daring_pinktech_47;

-- ============================================================
-- SKENARIO 1 (BERHASIL -> COMMIT)
-- Checkout 2 produk (AKS-001 qty 2 + AKS-002 qty 2 = 4 item <= 5),
-- stok cukup, pembayaran berhasil, lalu pesanan diproses.
-- Pemetaan: AB-01, AB-02, AB-03, AB-04, AB-05, AB-06, AB-07
-- ============================================================
START TRANSACTION;

-- [AB-01, AB-02] Buat header pesanan baru untuk pelanggan 1
INSERT INTO pesanan (tanggal_pesanan, id_pelanggan, alamat_pengiriman, ongkir_pesanan, total_pesanan, status_pesanan)
VALUES ('2026-10-06 10:00:00', 1, 'Penerima: arep, Metro, Lampung', 20000.00, 1340000.00, 'menunggu_pembayaran');
SET @id_psn1 := LAST_INSERT_ID();

-- [AB-02, AB-05] Tambah 2 baris detail (harga disalin dari harga_produk saat transaksi)
INSERT INTO detail_pesanan (id_pesanan, kode_produk, jumlah_produk, harga_saat_pesanan)
SELECT @id_psn1, kode_produk, 2, harga_produk FROM produk WHERE kode_produk = 'AKS-001';
INSERT INTO detail_pesanan (id_pesanan, kode_produk, jumlah_produk, harga_saat_pesanan)
SELECT @id_psn1, kode_produk, 2, harga_produk FROM produk WHERE kode_produk = 'AKS-002';

-- [AB-06 - Utang Desain] Cek total item lintas baris <= P + 2 (5) dan kurangi stok secara atomik
UPDATE produk SET stok_produk = stok_produk - 2 WHERE kode_produk = 'AKS-001' AND stok_produk >= 2;
UPDATE produk SET stok_produk = stok_produk - 2 WHERE kode_produk = 'AKS-002' AND stok_produk >= 2;

-- [AB-07] Catat pembayaran berstatus 'berhasil'
INSERT INTO pembayaran (id_pesanan, tanggal_pembayaran, metode_pembayaran, jumlah_pembayaran, status_pembayaran)
VALUES (@id_psn1, '2026-10-06 10:05:00', 'QRIS', 1340000.00, 'berhasil');

-- [AB-04 - Utang Desain] Ubah status pesanan ke 'diproses' HANYA jika pembayaran 'berhasil'
UPDATE pesanan
SET status_pesanan = 'diproses'
WHERE id_pesanan = @id_psn1
  AND EXISTS (
      SELECT 1 FROM pembayaran
      WHERE id_pesanan = @id_psn1 AND status_pembayaran = 'berhasil'
  );

-- Verifikasi kondisi sebelum COMMIT (total_item = 4 <= 5, sedang_transaksi = 1)
SELECT @id_psn1 AS id_pesanan,
       SUM(jumlah_produk) AS total_item,
       @@in_transaction AS sedang_transaksi
FROM detail_pesanan
WHERE id_pesanan = @id_psn1;

COMMIT;

-- Bukti tersimpan permanen
SELECT id_pesanan, status_pesanan, total_pesanan FROM pesanan WHERE id_pesanan = @id_psn1;


-- ============================================================
-- SKENARIO 2 (GAGAL MELANGGAR AB-06: total item > P + 2 -> ROLLBACK)
-- Checkout 2 produk (AKS-001 qty 3 + AKS-002 qty 3 = 6 item > batas 5 item)
-- ============================================================
START TRANSACTION;

INSERT INTO pesanan (tanggal_pesanan, id_pelanggan, alamat_pengiriman, ongkir_pesanan, total_pesanan, status_pesanan)
VALUES ('2026-10-06 11:00:00', 2, 'Penerima: nia Ramadhani, Bandar Lampung, Lampung', 22000.00, 2002000.00, 'menunggu_pembayaran');
SET @id_psn2 := LAST_INSERT_ID();

INSERT INTO detail_pesanan (id_pesanan, kode_produk, jumlah_produk, harga_saat_pesanan)
SELECT @id_psn2, kode_produk, 3, harga_produk FROM produk WHERE kode_produk = 'AKS-001';
INSERT INTO detail_pesanan (id_pesanan, kode_produk, jumlah_produk, harga_saat_pesanan)
SELECT @id_psn2, kode_produk, 3, harga_produk FROM produk WHERE kode_produk = 'AKS-002';

-- [AB-06 - Utang Desain] Cek total item lintas baris: 6 > 5 -> WAJIB ROLLBACK
SELECT @id_psn2 AS id_pesanan,
       SUM(jumlah_produk) AS total_item,
       @@in_transaction AS sedang_transaksi
FROM detail_pesanan
WHERE id_pesanan = @id_psn2;

ROLLBACK;

-- Bukti pesanan batal dan tidak tersimpan (0 baris)
SELECT * FROM pesanan WHERE id_pesanan = @id_psn2;


-- ============================================================
-- SKENARIO 3 (GAGAL MELANGGAR AB-04: proses sebelum bayar -> ROLLBACK)
-- Pembayaran masih 'menunggu', coba ubah pesanan ke 'diproses' -> 0 baris -> ROLLBACK
-- ============================================================
START TRANSACTION;

INSERT INTO pesanan (tanggal_pesanan, id_pelanggan, alamat_pengiriman, ongkir_pesanan, total_pesanan, status_pesanan)
VALUES ('2026-10-06 12:00:00', 3, 'Penerima: regina, Pringsewu, Lampung', 25000.00, 500000.00, 'menunggu_pembayaran');
SET @id_psn3 := LAST_INSERT_ID();

INSERT INTO detail_pesanan (id_pesanan, kode_produk, jumlah_produk, harga_saat_pesanan)
SELECT @id_psn3, kode_produk, 1, harga_produk FROM produk WHERE kode_produk = 'AKS-001';

-- [AB-07] Pembayaran masih 'menunggu' (belum berhasil)
INSERT INTO pembayaran (id_pesanan, tanggal_pembayaran, metode_pembayaran, jumlah_pembayaran, status_pembayaran)
VALUES (@id_psn3, NULL, 'Transfer Bank', 500000.00, 'menunggu');

-- [AB-04 - Utang Desain] Coba proses pesanan: ditolak (0 baris terpengaruh) karena belum bayar
UPDATE pesanan
SET status_pesanan = 'diproses'
WHERE id_pesanan = @id_psn3
  AND EXISTS (
      SELECT 1 FROM pembayaran
      WHERE id_pesanan = @id_psn3 AND status_pembayaran = 'berhasil'
  );

SELECT ROW_COUNT() AS pesanan_diproses, @@in_transaction AS sedang_transaksi;

ROLLBACK;

-- Bukti transaksi dibatalkan (0 baris)
SELECT * FROM pesanan WHERE id_pesanan = @id_psn3;
