
USE toko_daring_pinktech_47;

SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- --------------------------------------------------------------------
-- Kueri 01 (Subquery Skalar - Produk Harga di Atas Rata-rata)
-- Pertanyaan: Produk apa saja yang harga jualnya di atas rata-rata harga seluruh produk PinkTech?
-- Hasil yang diharapkan: 3 produk termahal (Lenovo LOQ 15, ASUS Vivobook 14, PC Rakitan Ryzen 5).
-- --------------------------------------------------------------------
SELECT kode_produk,
       nama_produk,
       kode_kategori,
       harga_produk
FROM produk
WHERE harga_produk > (SELECT AVG(harga_produk) FROM produk)
ORDER BY harga_produk DESC;

-- --------------------------------------------------------------------
-- Kueri 02 (Subquery Berkorelasi NOT EXISTS - Mendukung KI-05)
-- Pertanyaan: Pesanan mana saja yang belum memiliki catatan pengiriman?
-- Perbandingan Modul 10: Kueri ini menjawab kebutuhan yang sama dengan LEFT JOIN Kueri 03 di Modul 10.
-- Hasil yang diharapkan: 6 pesanan (id_pesanan 25 s.d. 30).
-- --------------------------------------------------------------------
SELECT ps.id_pesanan,
       ps.tanggal_pesanan,
       ps.total_pesanan,
       ps.status_pesanan
FROM pesanan ps
WHERE NOT EXISTS (
    SELECT 1
    FROM pengiriman pg
    WHERE pg.id_pesanan = ps.id_pesanan
)
ORDER BY ps.id_pesanan ASC;

-- --------------------------------------------------------------------
-- Kueri 03 (Tabel Turunan / Derived Table - Mendukung KI-06)
-- Pertanyaan: Berapa rata-rata, minimum, dan maksimum total belanja per pelanggan (pesanan tidak dibatalkan)?
-- Hasil yang diharapkan: 1 baris ringkasan dari total belanja 5 pelanggan pada tabel turunan AS t.
-- --------------------------------------------------------------------
SELECT ROUND(AVG(t.total_belanja), 2) AS rata_belanja_pelanggan,
       MIN(t.total_belanja) AS belanja_terkecil,
       MAX(t.total_belanja) AS belanja_terbesar
FROM (
    SELECT id_pelanggan,
           SUM(total_pesanan) AS total_belanja
    FROM pesanan
    WHERE status_pesanan <> 'dibatalkan'
    GROUP BY id_pelanggan
) AS t;

-- --------------------------------------------------------------------
-- Kueri 04 (Operasi Himpunan 1: EXCEPT - Mendukung KI-05)
-- Pertanyaan: Daftar id_pesanan mana saja yang tercatat di pesanan tetapi belum masuk tabel pengiriman?
-- Hasil yang diharapkan: 6 baris id_pesanan (25, 26, 27, 28, 29, 30).
-- --------------------------------------------------------------------
SELECT id_pesanan FROM pesanan
EXCEPT
SELECT id_pesanan FROM pengiriman;

-- --------------------------------------------------------------------
-- Kueri 05 (Operasi Himpunan 2: UNION ALL - Rekap Pesanan Bermasalah / Menunggu)
-- Pertanyaan: Gabungkan daftar pesanan yang pembayarannya menunggu dan yang gagal beserta label keterangannya!
-- Hasil yang diharapkan: 6 baris (3 pembayaran menunggu id 25-27 dan 3 pembayaran gagal id 28-30).
-- --------------------------------------------------------------------
SELECT id_pesanan,
       metode_pembayaran,
       jumlah_pembayaran,
       'Menunggu Pembayaran' AS keterangan
FROM pembayaran
WHERE status_pembayaran = 'menunggu'
UNION ALL
SELECT id_pesanan,
       metode_pembayaran,
       jumlah_pembayaran,
       'Pembayaran Gagal' AS keterangan
FROM pembayaran
WHERE status_pembayaran = 'gagal'
ORDER BY id_pesanan ASC;

-- --------------------------------------------------------------------
-- Kueri 06 (Uji Jebakan NOT IN pada Data Proyek PinkTech)
-- Pengujian: Membandingkan NOT IN terhadap NOT EXISTS (Kueri 02) untuk mencari pesanan tanpa pengiriman.
-- Analisis: Pada DDL PinkTech, kolom pengiriman.id_pesanan didefinisikan NOT NULL,
-- sehingga tidak ada nilai NULL di subquery dan NOT IN aman mengembalikan 6 baris (25-30) sama seperti NOT EXISTS.
-- --------------------------------------------------------------------
SELECT id_pesanan,
       tanggal_pesanan,
       total_pesanan,
       status_pesanan
FROM pesanan
WHERE id_pesanan NOT IN (SELECT id_pesanan FROM pengiriman)
ORDER BY id_pesanan ASC;
