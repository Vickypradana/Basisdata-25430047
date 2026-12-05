USE kopma_47;

SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- D.1 CTE dan Peringkat per Kategori

    SELECT b.kategori_barang,
           b.nama_barang,
           SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
    FROM detail_penjualan d
    JOIN barang b ON b.id_barang = d.id_barang
    GROUP BY b.id_barang, b.kategori_barang, b.nama_barang
)
SELECT kategori_barang,
       nama_barang,
       omzet,
       RANK() OVER (PARTITION BY kategori_barang ORDER BY omzet DESC) AS peringkat
FROM omzet_barang
ORDER BY kategori_barang, peringkat;

-- D.2 CTE Rekursif: Hari Tanpa Penjualan

WITH RECURSIVE kalender AS (
    SELECT DATE('2026-10-01') AS tgl_kalender
    UNION ALL
    SELECT tgl_kalender + INTERVAL 1 DAY
    FROM kalender
    WHERE tgl_kalender < '2026-10-14'
)
SELECT k.tgl_kalender,
       COUNT(p.id_penjualan) AS nota
FROM kalender k
LEFT JOIN penjualan p ON DATE(p.tgl_penjualan) = k.tgl_kalender
GROUP BY k.tgl_kalender
HAVING nota = 0;

-- =============================================
-- D.3 Total Berjalan dan Perubahan Harian
-- =============================================
-- Omzet harian 1-10 Oktober, total kumulatif berjalan, dan selisih dari hari penjualan sebelumnya
-- Hasil yang diharapkan: 4 hari penjualan (05, 06, 08, 10 Okt) dengan kumulatif akhir 64000.00
WITH harian AS (
    SELECT DATE(p.tgl_penjualan) AS tanggal,
           SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
    FROM penjualan p
    JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
    WHERE p.tgl_penjualan >= '2026-10-01'
      AND p.tgl_penjualan <  '2026-10-11'
    GROUP BY DATE(p.tgl_penjualan)
)
SELECT tanggal,
       omzet,
       SUM(omzet) OVER (ORDER BY tanggal) AS kumulatif,
       omzet - LAG(omzet) OVER (ORDER BY tanggal) AS selisih
FROM harian;


-- E. Latihan dan Modifikasi


-- E.1: Tepat satu nota dengan belanja terbesar untuk setiap anggota memakai ROW_NUMBER()
-- Hasil yang diharapkan: 10 baris (1 nota terbesar per anggota yang pernah berbelanja)
WITH total_nota_anggota AS (
    SELECT a.no_anggota,
           a.nama_anggota,
           p.no_nota_penjualan,
           SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS total_belanja
    FROM anggota a
    JOIN penjualan p        ON p.id_anggota   = a.id_anggota
    JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
    GROUP BY a.id_anggota, a.no_anggota, a.nama_anggota, p.id_penjualan, p.no_nota_penjualan
),
peringkat_nota AS (
    SELECT no_anggota,
           nama_anggota,
           no_nota_penjualan,
           total_belanja,
           ROW_NUMBER() OVER (PARTITION BY no_anggota ORDER BY total_belanja DESC, no_nota_penjualan ASC) AS rn
    FROM total_nota_anggota
)
SELECT no_anggota,
       nama_anggota,
       no_nota_penjualan,
       total_belanja
FROM peringkat_nota
WHERE rn = 1
ORDER BY total_belanja DESC;

-- E.2: Pangsa omzet setiap kategori terhadap total bulanan (%) dengan SUM() OVER (PARTITION BY bulan)
-- Hasil yang diharapkan: 6 baris (3 kategori x 2 bulan) dengan total pangsa tiap bulan = 100%
WITH omzet_kategori_bulan AS (
    SELECT DATE_FORMAT(p.tgl_penjualan, '%Y-%m') AS bulan,
           b.kategori_barang,
           SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
    FROM penjualan p
    JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
    JOIN barang b           ON b.id_barang    = d.id_barang
    GROUP BY DATE_FORMAT(p.tgl_penjualan, '%Y-%m'), b.kategori_barang
)
SELECT bulan,
       kategori_barang,
       omzet,
       SUM(omzet) OVER (PARTITION BY bulan) AS total_bulanan,
       ROUND(omzet * 100 / SUM(omzet) OVER (PARTITION BY bulan), 2) AS pangsa_persen
FROM omzet_kategori_bulan
ORDER BY bulan, pangsa_persen DESC;



