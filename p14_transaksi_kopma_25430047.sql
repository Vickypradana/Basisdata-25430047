USE kopma_47;


-- D.1a Transaksi Penjualan dengan Pemeriksaan Stok — GAGAL (qty 10 > stok 6)
-- Harapan: baris_stok_berubah = 0 -> ROLLBACK (nota tidak tersimpan, stok tetap 6)

SELECT kode_barang, nama_barang, stok_barang
FROM barang
WHERE kode_barang = 'MKN-001';

START TRANSACTION;
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
VALUES ('PJ-2611-0900', '2026-11-01 09:00:00', 3, 4, 50000);
SET @id := LAST_INSERT_ID();
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT @id, id_barang, 10, harga_jual_barang
FROM barang
WHERE kode_barang = 'MKN-001';
UPDATE barang
SET stok_barang = stok_barang - 10
WHERE kode_barang = 'MKN-001' AND stok_barang >= 10;
SELECT ROW_COUNT() AS baris_stok_berubah;
ROLLBACK;

-- Verifikasi pasca ROLLBACK: nota tidak ada & stok Roti Cokelat tetap 6
SELECT * FROM penjualan WHERE no_nota_penjualan = 'PJ-2611-0900';
SELECT kode_barang, nama_barang, stok_barang FROM barang WHERE kode_barang = 'MKN-001';


-- D.1b Transaksi Penjualan dengan Pemeriksaan Stok — BERHASIL (qty 2 <= stok 6)
-- Harapan: baris_stok_berubah = 1 -> COMMIT (nota tersimpan, stok berkurang jadi 4)

INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
VALUES ('PJ-2611-0900', '2026-11-01 09:00:00', 3, 4, 15000);
SET @id := LAST_INSERT_ID();
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT @id, id_barang, 2, harga_jual_barang
FROM barang
WHERE kode_barang = 'MKN-001';
UPDATE barang
SET stok_barang = stok_barang - 2
WHERE kode_barang = 'MKN-001' AND stok_barang >= 2;
SELECT ROW_COUNT() AS baris_stok_berubah;
COMMIT;

-- Verifikasi pasca COMMIT: nota ada & stok Roti Cokelat berkurang 2
SELECT * FROM penjualan WHERE no_nota_penjualan = 'PJ-2611-0900';
SELECT kode_barang, nama_barang, stok_barang FROM barang WHERE kode_barang = 'MKN-001';


-- D.2 Galat Tidak Menutup Transaksi (disarankan via klien mysql CLI)
-- Harapan: UPDATE ditolak ERROR 4025 CHECK constraint,
--          tapi SELECT @@in_transaction tetap 1 sampai ROLLBACK

-- START TRANSACTION;
-- UPDATE barang SET stok_barang = stok_barang - 10 WHERE kode_barang = 'MKN-001';
-- SELECT @@in_transaction;
-- ROLLBACK;

-- D.3 Mensimulasikan Listrik Padam (2 jendela klien mysql CLI)
-- Jendela 1: jalankan blok di bawah lalu tutup jendela TANPA COMMIT

-- START TRANSACTION;
-- INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
-- VALUES ('PJ-2611-0901', '2026-11-01 09:30:00', 3, 4, 10000);
-- SET @id := LAST_INSERT_ID();
-- INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
-- SELECT @id, id_barang, 1, harga_jual_barang FROM barang WHERE kode_barang = 'MKN-001';
-- (tutup jendela 1 tanpa COMMIT!)
--
-- Jendela 2: periksa apakah nota ada (harapan: kosong / 0 baris)
-- SELECT * FROM penjualan WHERE no_nota_penjualan = 'PJ-2611-0901';


-- D.4a Commit Implisit karena DDL (CREATE TABLE di tengah transaksi)
-- Harapan: walau ROLLBACK, nota PJ-2611-0902 TETAP TERSIMPAN!

START TRANSACTION;
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
VALUES ('PJ-2611-0902', '2026-11-01 10:00:00', 3, 4, 5000);
CREATE TABLE uji_commit (x INT);
ROLLBACK;

SELECT * FROM penjualan WHERE no_nota_penjualan = 'PJ-2611-0902';

-- Bersihkan nota uji dan tabel uji_commit
DELETE FROM penjualan WHERE no_nota_penjualan = 'PJ-2611-0902';
DROP TABLE IF EXISTS uji_commit;


-- D.4b SAVEPOINT dan ROLLBACK TO SAVEPOINT
-- Harapan: stok Pulpen Gel 0.5 hanya bertambah 1 (bukan +101)

SELECT kode_barang, nama_barang, stok_barang
FROM barang
WHERE nama_barang = 'Pulpen Gel 0.5';

START TRANSACTION;
UPDATE barang SET stok_barang = stok_barang + 1 WHERE nama_barang = 'Pulpen Gel 0.5';
SAVEPOINT sp_tambah_satu;
UPDATE barang SET stok_barang = stok_barang + 100 WHERE nama_barang = 'Pulpen Gel 0.5';
ROLLBACK TO SAVEPOINT sp_tambah_satu;
COMMIT;

SELECT kode_barang, nama_barang, stok_barang
FROM barang
WHERE nama_barang = 'Pulpen Gel 0.5';


-- E.1 Transaksi Penerimaan Barang dari Pemasok
-- Tambah kolom status_pembelian jika belum ada, lalu terima pembelian status 'dipesan'

ALTER TABLE pembelian
ADD COLUMN IF NOT EXISTS status_pembelian ENUM('dipesan', 'diterima', 'batal') NOT NULL DEFAULT 'dipesan';

-- Skenario 1: Penerimaan pembelian id_pembelian = 1 (status 'dipesan' -> 'diterima')
START TRANSACTION;
UPDATE pembelian
SET status_pembelian = 'diterima'
WHERE id_pembelian = 1 AND status_pembelian = 'dipesan';
SELECT ROW_COUNT() AS pembelian_berubah;
UPDATE barang b
JOIN detail_pembelian dp ON dp.id_barang = b.id_barang
SET b.stok_barang = b.stok_barang + dp.qty_detail_pembelian
WHERE dp.id_pembelian = 1;
COMMIT;

-- Skenario 2: Coba terima lagi id_pembelian = 1 (sudah 'diterima', bukan 'dipesan')
START TRANSACTION;
UPDATE pembelian
SET status_pembelian = 'diterima'
WHERE id_pembelian = 1 AND status_pembelian = 'dipesan';
SELECT ROW_COUNT() AS pembelian_berubah;   -- 0 -> bukan 'dipesan', jadi ROLLBACK
ROLLBACK;


-- E.2 Transaksi Nota dengan Batas Maksimal Item P + 2 (P = 3 -> maks 5 item)
-- Cek total qty/baris detail > 5 -> ROLLBACK

START TRANSACTION;
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
VALUES ('PJ-2611-0903', '2026-11-01 11:00:00', 3, 4, 30000);
SET @id_nota := LAST_INSERT_ID();
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT @id_nota, id_barang, 2, harga_jual_barang FROM barang WHERE id_barang IN (1, 2, 3);
SELECT COUNT(*) AS jml_baris, SUM(qty_detail_penjualan) AS total_item
FROM detail_penjualan
WHERE id_penjualan = @id_nota;
-- total_item = 6 > batas P + 2 = 5 -> ROLLBACK!
ROLLBACK;

SELECT * FROM penjualan WHERE no_nota_penjualan = 'PJ-2611-0903';
