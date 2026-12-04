
USE kopma_47;

SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- =============================================
-- D.1 Subquery Skalar
-- =============================================
-- Barang yang harganya di atas rata-rata semua barang
-- Hasil yang diharapkan: 6 barang, dipimpin Kopi Susu Kaleng (11500.00)
SELECT kode_barang,
       nama_barang,
       harga_jual_barang
FROM barang
WHERE harga_jual_barang > (SELECT AVG(harga_jual_barang) FROM barang)
ORDER BY harga_jual_barang DESC;

-- =============================================
-- D.2 NOT IN dibandingkan NOT EXISTS
-- =============================================
-- Cara 1: NOT IN (jebakan NULL -> hasil: 0 baris karena ada penjualan.id_anggota IS NULL)
SELECT no_anggota, nama_anggota
FROM anggota
WHERE id_anggota NOT IN (SELECT id_anggota FROM penjualan);

-- Cara 2: NOT EXISTS (aman terhadap NULL -> hasil: A-0459 Dina Permata dan A-0466 Kurnia P.)
SELECT a.no_anggota, a.nama_anggota, a.status_anggota
FROM anggota a
WHERE NOT EXISTS (
    SELECT 1
    FROM penjualan p
    WHERE p.id_anggota = a.id_anggota
);

-- =============================================
-- D.3 Tabel Turunan (Derived Table)
-- =============================================
-- Rata-rata total per nota: total tiap nota dihitung dulu di tabel turunan AS t, baru dirata-ratakan
-- Hasil yang diharapkan: rata_nota = 15980 (1198500 / 75 nota)
SELECT ROUND(AVG(t.total), 0) AS rata_nota
FROM (
    SELECT d.id_penjualan,
           SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS total
    FROM detail_penjualan d
    GROUP BY d.id_penjualan
) AS t;

-- =============================================
-- D.4 Operasi Himpunan (INTERSECT dan EXCEPT)
-- =============================================
-- 1) INTERSECT: barang yang pernah dibeli dari pemasok DAN pernah terjual (hasil: id_barang 1..11)
SELECT id_barang FROM detail_pembelian
INTERSECT
SELECT id_barang FROM detail_penjualan;

-- 2) EXCEPT: barang yang pernah dibeli dari pemasok TETAPI belum pernah terjual (hasil: id_barang = 12)
SELECT id_barang FROM detail_pembelian
EXCEPT
SELECT id_barang FROM detail_penjualan;

-- =============================================
-- E. Latihan dan Modifikasi
-- =============================================

-- E.1 (1): Tulis ulang INTERSECT memakai IN
-- Hasil yang diharapkan: id_barang 1 s.d. 11 (sama dengan INTERSECT)
SELECT DISTINCT id_barang
FROM detail_pembelian
WHERE id_barang IN (SELECT id_barang FROM detail_penjualan)
ORDER BY id_barang;

-- E.1 (2): Tulis ulang INTERSECT memakai EXISTS
-- Hasil yang diharapkan: id_barang 1 s.d. 11 (sama dengan INTERSECT dan IN)
SELECT DISTINCT dp.id_barang
FROM detail_pembelian dp
WHERE EXISTS (
    SELECT 1
    FROM detail_penjualan dj
    WHERE dj.id_barang = dp.id_barang
)
ORDER BY dp.id_barang;

-- E.2: Daftar kontak gabungan anggota dan pemasok dengan UNION ALL urut nama
-- Hasil yang diharapkan: 14 baris (12 anggota + 2 pemasok) urut abjad berdasarkan nama
SELECT nama_anggota AS nama,
       IFNULL(no_hp_anggota, '-') AS telepon_hp,
       'anggota' AS jenis
FROM anggota
UNION ALL
SELECT nama_pemasok AS nama,
       IFNULL(telepon_pemasok, '-') AS telepon_hp,
       'pemasok' AS jenis
FROM pemasok
ORDER BY nama ASC;




