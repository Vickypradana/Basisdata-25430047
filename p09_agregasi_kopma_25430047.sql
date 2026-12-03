
USE kopma_47;

SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

SELECT COUNT(*) AS nota,
       MIN(tgl_penjualan) AS awal,
       MAX(tgl_penjualan) AS akhir
FROM penjualan;



SELECT p.no_nota_penjualan,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS jumlah
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.no_nota_penjualan = 'PJ-2609-0001'
GROUP BY p.id_penjualan, p.no_nota_penjualan;

-- KI-01: Laporan omzet harian minggu pertama September dengan baris total WITH ROLLUP
-- Hasil yang diharapkan: 5 hari (2-7 Sept) + baris NULL total (10 nota, 200000.00)
SELECT DATE(p.tgl_penjualan) AS tanggal,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.tgl_penjualan >= '2026-09-01' AND p.tgl_penjualan < '2026-09-08'
GROUP BY DATE(p.tgl_penjualan) WITH ROLLUP;

-- KI-01: Laporan omzet bulanan (September dan Oktober)
-- Hasil yang diharapkan: 2026-09 = 39 nota (691000.00), 2026-10 = 36 nota (507500.00)
SELECT DATE_FORMAT(p.tgl_penjualan, '%Y-%m') AS bulan,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
GROUP BY DATE_FORMAT(p.tgl_penjualan, '%Y-%m')
ORDER BY bulan;

-- D.4 (1): Kasir yang melayani lebih dari 20 nota
-- Hasil yang diharapkan: K01 Dimas (32) dan K02 Sari (28)
SELECT pt.kode_petugas, pt.nama_petugas, COUNT(*) AS nota
FROM penjualan p
JOIN petugas pt ON pt.id_petugas = p.id_petugas
GROUP BY pt.id_petugas, pt.kode_petugas, pt.nama_petugas
HAVING COUNT(*) > 20;

-- D.4 (2): Barang yang total qty terjualnya kurang dari 10
-- Hasil yang diharapkan: Spidol Papan (8) dan Teh Botol (9)
SELECT b.kode_barang, b.nama_barang, SUM(d.qty_detail_penjualan) AS total_qty
FROM barang b
JOIN detail_penjualan d ON d.id_barang = b.id_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
HAVING SUM(d.qty_detail_penjualan) < 10
ORDER BY total_qty ASC;


-- E. Latihan dan Modifikasi


-- E.1: Total nota lengkap dengan diskon 5% anggota aktif dan kembalian > Rp4.000
-- Hasil yang diharapkan: daftar 28 nota dengan kembalian di atas 4000
SELECT p.no_nota_penjualan,
       IFNULL(a.status_anggota, 'umum') AS status_pembeli,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS total_kotor,
       ROUND(SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) *
             CASE WHEN a.status_anggota = 'aktif' THEN 0.95 ELSE 1 END, 0) AS total_akhir,
       p.bayar_penjualan,
       p.bayar_penjualan - ROUND(SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) *
             CASE WHEN a.status_anggota = 'aktif' THEN 0.95 ELSE 1 END, 0) AS kembalian
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
LEFT JOIN anggota a ON a.id_anggota = p.id_anggota
GROUP BY p.id_penjualan, p.no_nota_penjualan, a.status_anggota, p.bayar_penjualan
HAVING kembalian > 4000
ORDER BY kembalian DESC;

-- E.2: Omzet per kategori barang per bulan dengan WITH ROLLUP
-- Hasil yang diharapkan: subtotal tiap kategori per bulan, baris NULL kategori = subtotal bulanan,
-- dan baris NULL bulan + NULL kategori = grand total keseluruhan (1198500.00)
SELECT DATE_FORMAT(p.tgl_penjualan, '%Y-%m') AS bulan,
       b.kategori_barang,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
JOIN barang b ON b.id_barang = d.id_barang
GROUP BY DATE_FORMAT(p.tgl_penjualan, '%Y-%m'), b.kategori_barang WITH ROLLUP;



