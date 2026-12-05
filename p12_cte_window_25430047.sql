
-- 4 Laporan dengan CTE Bernama & Window Function:
-- 1) Peringkat per kelompok (DENSE_RANK)
-- 2) Total berjalan (SUM OVER)
-- 3) Perubahan antarperiode (LAG)
-- 4) CTE Rekursif (deret tanggal kalender)

USE toko_daring_pinktech_47;

SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');


-- Laporan 01 (Peringkat per Kelompok - KI-02)
-- CTE: omzet_per_produk
-- Window Function: DENSE_RANK() OVER (PARTITION BY nama_kategori ORDER BY total_omzet DESC)
-- Hasil yang diharapkan: 11 produk diberi peringkat omzet di dalam masing-masing 5 kategori
-- tanpa lompatan peringkat jika ada nilai kembar.

WITH omzet_per_produk AS (
    SELECT kt.nama_kategori,
           pr.kode_produk,
           pr.nama_produk,
           SUM(dp.jumlah_produk) AS total_terjual,
           SUM(dp.subtotal_detail) AS total_omzet
    FROM detail_pesanan dp
    JOIN produk   pr ON pr.kode_produk   = dp.kode_produk
    JOIN kategori kt ON kt.kode_kategori = pr.kode_kategori
    JOIN pesanan  ps ON ps.id_pesanan    = dp.id_pesanan
    WHERE ps.status_pesanan <> 'dibatalkan'
    GROUP BY kt.nama_kategori, pr.kode_produk, pr.nama_produk
)
SELECT nama_kategori,
       kode_produk,
       nama_produk,
       total_terjual,
       total_omzet,
       DENSE_RANK() OVER (
           PARTITION BY nama_kategori
           ORDER BY total_omzet DESC
       ) AS peringkat_kategori
FROM omzet_per_produk
ORDER BY nama_kategori, peringkat_kategori;


-- Laporan 02 (Total Berjalan / Running Total - KI-01)
-- CTE: omzet_harian_pinktech
-- Window Function: SUM(omzet_harian) OVER (ORDER BY tanggal)
-- Hasil yang diharapkan: 5 hari penjualan (1-5 Okt 2026) dengan total kumulatif
-- akhir sebesar 312360700.00 (27 pesanan non-batal).

WITH omzet_harian_pinktech AS (
    SELECT DATE(tanggal_pesanan) AS tanggal,
           COUNT(*) AS jumlah_pesanan,
           SUM(total_pesanan) AS omzet_harian
    FROM pesanan
    WHERE status_pesanan <> 'dibatalkan'
    GROUP BY DATE(tanggal_pesanan)
)
SELECT tanggal,
       jumlah_pesanan,
       omzet_harian,
       SUM(omzet_harian) OVER (ORDER BY tanggal) AS omzet_kumulatif
FROM omzet_harian_pinktech
ORDER BY tanggal;


-- Laporan 03 (Perubahan Antarperiode dengan LAG - KI-01)
-- CTE: tren_omzet_harian
-- Window Function: LAG(omzet_harian) OVER (ORDER BY tanggal)
-- Hasil yang diharapkan: 5 hari penjualan dengan kolom omzet hari sebelumnya,
-- selisih rupiah, dan persentase perubahan harian (baris 1 = NULL).

WITH tren_omzet_harian AS (
    SELECT DATE(tanggal_pesanan) AS tanggal,
           SUM(total_pesanan) AS omzet_harian
    FROM pesanan
    WHERE status_pesanan <> 'dibatalkan'
    GROUP BY DATE(tanggal_pesanan)
)
SELECT tanggal,
       omzet_harian,
       LAG(omzet_harian) OVER (ORDER BY tanggal) AS omzet_hari_sebelumnya,
       omzet_harian - LAG(omzet_harian) OVER (ORDER BY tanggal) AS selisih_harian,
       ROUND(
           (omzet_harian - LAG(omzet_harian) OVER (ORDER BY tanggal)) * 100
           / LAG(omzet_harian) OVER (ORDER BY tanggal),
           2
       ) AS perubahan_persen
FROM tren_omzet_harian
ORDER BY tanggal;


-- Laporan 04 (CTE Rekursif - Kalender 1-7 Oktober & Hari Tanpa Pesanan)
-- CTE Rekursif: kalender_oktober_minggu1
-- Hasil yang diharapkan: 7 tanggal (1-7 Okt 2026); tanggal 1-5 ada pesanan,
-- sedangkan tanggal 2026-10-06 dan 2026-10-07 tampil dengan 0 pesanan (tanpa transaksi).

WITH RECURSIVE kalender_oktober_minggu1 AS (
    SELECT DATE('2026-10-01') AS tgl_kalender
    UNION ALL
    SELECT tgl_kalender + INTERVAL 1 DAY
    FROM kalender_oktober_minggu1
    WHERE tgl_kalender < '2026-10-07'
)
SELECT k.tgl_kalender,
       COUNT(ps.id_pesanan) AS jumlah_pesanan,
       IFNULL(SUM(ps.total_pesanan), 0) AS total_omzet,
       CASE
           WHEN COUNT(ps.id_pesanan) = 0 THEN 'Tidak ada pesanan'
           ELSE 'Ada pesanan'
       END AS status_hari
FROM kalender_oktober_minggu1 k
LEFT JOIN pesanan ps
       ON DATE(ps.tanggal_pesanan) = k.tgl_kalender
      AND ps.status_pesanan <> 'dibatalkan'
GROUP BY k.tgl_kalender
ORDER BY k.tgl_kalender;
