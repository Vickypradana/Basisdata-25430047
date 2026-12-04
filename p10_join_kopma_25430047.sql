USE kopma_47;

SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');


-- D.1 INNER JOIN: Barang Terlaris (KI-02)
SELECT b.kode_barang,
       b.nama_barang,
       SUM(d.qty_detail_penjualan) AS terjual
FROM detail_penjualan d
JOIN barang    b ON b.id_barang    = d.id_barang
JOIN penjualan p ON p.id_penjualan = d.id_penjualan
WHERE p.tgl_penjualan >= '2026-10-01'
  AND p.tgl_penjualan <  '2026-11-01'
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
ORDER BY terjual DESC
LIMIT 5;


-- D.2 JOIN Tiga Tabel: Anggota Belanja Terbesar (KI-04)
       a.nama_anggota,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS belanja
FROM anggota a
JOIN penjualan p        ON p.id_anggota   = a.id_anggota
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
GROUP BY a.id_anggota, a.no_anggota, a.nama_anggota
ORDER BY belanja DESC
LIMIT 5;


-- D.3 LEFT JOIN: Data Tanpa Pasangan
SELECT b.kode_barang,
       b.nama_barang,
       COUNT(d.id_barang) AS baris_terjual
FROM barang b
LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
HAVING COUNT(d.id_barang) = 0;

-- =============================================
-- D.4 Membuktikan Perkalian Kartesius
-- =============================================
-- 1) Tanpa syarat penggabungan (perkalian Kartesius: 75 x 149 = 11175 baris)
SELECT COUNT(*) AS jumlah_kartesius
FROM penjualan, detail_penjualan;

-- 2) Dengan syarat penggabungan yang benar (hasilnya tepat 149 baris)
SELECT COUNT(*) AS jumlah_join_benar
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan;

-- =============================================
-- E. Latihan dan Modifikasi
-- =============================================

-- E.1: Nota bulan Oktober beserta nama kasir dan nama anggota (pembeli umum tampil 'Umum')
-- Jalur ERD: penjualan -> petugas dan penjualan -> anggota (LEFT JOIN)
-- Hasil yang diharapkan: 36 nota Oktober lengkap dengan kasir dan anggota ('Umum' jika NULL)
SELECT p.no_nota_penjualan,
       p.tgl_penjualan,
       pt.nama_petugas AS kasir,
       IFNULL(a.nama_anggota, 'Umum') AS anggota,
       p.bayar_penjualan
FROM penjualan p
JOIN petugas pt     ON pt.id_petugas = p.id_petugas
LEFT JOIN anggota a ON a.id_anggota  = p.id_anggota
WHERE p.tgl_penjualan >= '2026-10-01'
  AND p.tgl_penjualan <  '2026-11-01'
ORDER BY p.tgl_penjualan ASC;

-- E.2: Bukti AB-04 pada Pulpen Gel 0.5 (sebelum & sesudah 15 Oktober)
-- Jalur ERD: penjualan -> detail_penjualan -> barang
-- Hasil yang diharapkan: nota sebelum 15 Okt mencatat harga_saat_transaksi = 4000.00,
-- sedangkan mulai 15 Okt = 4500.00, sementara harga_sekarang di tabel barang = 4500.00
SELECT p.no_nota_penjualan,
       DATE(p.tgl_penjualan) AS tanggal,
       b.nama_barang,
       d.qty_detail_penjualan,
       d.harga_satuan_detail_penjualan AS harga_saat_transaksi,
       b.harga_jual_barang AS harga_sekarang
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
JOIN barang b           ON b.id_barang    = d.id_barang
WHERE b.kode_barang = 'ATK-001'
ORDER BY p.tgl_penjualan ASC;




