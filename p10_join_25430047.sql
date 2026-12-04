
USE toko_daring_pinktech_47;

SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- --------------------------------------------------------------------
-- Kueri 01 (Mendukung KI-02 - INNER JOIN 4 Tabel + Agregasi)
-- Pertanyaan: Produk dan kategori apa saja yang paling laris terjual pada pesanan yang tidak dibatalkan?
-- Jalur ERD: kategori -> produk -> detail_pesanan -> pesanan
-- Hasil yang diharapkan: 5 produk terlaris beserta nama kategorinya urut dari total terjual terbanyak.
-- --------------------------------------------------------------------
SELECT pr.kode_produk,
       pr.nama_produk,
       kt.nama_kategori,
       SUM(dp.jumlah_produk) AS total_terjual,
       SUM(dp.subtotal_detail) AS total_omzet
FROM detail_pesanan dp
JOIN produk   pr ON pr.kode_produk   = dp.kode_produk
JOIN kategori kt ON kt.kode_kategori = pr.kode_kategori
JOIN pesanan  ps ON ps.id_pesanan    = dp.id_pesanan
WHERE ps.status_pesanan <> 'dibatalkan'
GROUP BY pr.kode_produk, pr.nama_produk, kt.nama_kategori
ORDER BY total_terjual DESC, total_omzet DESC
LIMIT 5;

-- --------------------------------------------------------------------
-- Kueri 02 (Mendukung KI-06 - INNER JOIN 3 Tabel + Agregasi)
-- Pertanyaan: Siapa pelanggan dengan total pembelian terbesar pada pesanan yang tidak dibatalkan?
-- Jalur ERD: pelanggan -> pesanan -> detail_pesanan
-- Hasil yang diharapkan: 5 pelanggan urut dari total belanja terbesar (regina, nia Ramadhani, arep, galeh Saputra, alwann).
-- --------------------------------------------------------------------
SELECT pl.id_pelanggan,
       pl.nama_pelanggan,
       COUNT(DISTINCT ps.id_pesanan) AS jumlah_pesanan,
       SUM(dp.subtotal_detail) AS total_belanja_produk
FROM pelanggan pl
JOIN pesanan        ps ON ps.id_pelanggan = pl.id_pelanggan
JOIN detail_pesanan dp ON dp.id_pesanan   = ps.id_pesanan
WHERE ps.status_pesanan <> 'dibatalkan'
GROUP BY pl.id_pelanggan, pl.nama_pelanggan
ORDER BY total_belanja_produk DESC;

-- --------------------------------------------------------------------
-- Kueri 03 (Mendukung KI-05 - LEFT JOIN untuk Data Tanpa Pasangan)
-- Pertanyaan: Pesanan mana saja yang belum memiliki catatan pengiriman di tabel pengiriman?
-- Jalur ERD: pelanggan -> pesanan -> pengiriman (LEFT JOIN)
-- Hasil yang diharapkan: 6 pesanan tanpa pasangan di pengiriman (id 25-27 menunggu_pembayaran dan id 28-30 dibatalkan).
-- --------------------------------------------------------------------
SELECT ps.id_pesanan,
       ps.tanggal_pesanan,
       pl.nama_pelanggan,
       ps.total_pesanan,
       ps.status_pesanan,
       pg.id_pengiriman
FROM pesanan ps
JOIN pelanggan       pl ON pl.id_pelanggan = ps.id_pelanggan
LEFT JOIN pengiriman pg ON pg.id_pesanan   = ps.id_pesanan
WHERE pg.id_pengiriman IS NULL
ORDER BY ps.id_pesanan ASC;

-- --------------------------------------------------------------------
-- Kueri 04 (Mendukung KI-01 & KI-04 - INNER JOIN 3 Tabel)
-- Pertanyaan: Bagaimana daftar transaksi pesanan yang pembayarannya berhasil beserta nama pelanggan dan metodenya?
-- Jalur ERD: pelanggan -> pesanan -> pembayaran
-- Hasil yang diharapkan: 10 transaksi pembayaran berhasil terbaru lengkap dengan nama pelanggan, metode, dan nominal.
-- --------------------------------------------------------------------
SELECT ps.id_pesanan,
       DATE_FORMAT(ps.tanggal_pesanan, '%d-%m-%Y %H:%i') AS tgl_pesan,
       pl.nama_pelanggan,
       pb.metode_pembayaran,
       pb.jumlah_pembayaran,
       pb.status_pembayaran
FROM pesanan ps
JOIN pelanggan  pl ON pl.id_pelanggan = ps.id_pelanggan
JOIN pembayaran pb ON pb.id_pesanan   = ps.id_pesanan
WHERE pb.status_pembayaran = 'berhasil'
ORDER BY ps.tanggal_pesanan DESC
LIMIT 10;

-- --------------------------------------------------------------------
-- Kueri 05 (Self Join - Pasangan Pelanggan dari Alamat yang Sama)
-- Pertanyaan: Siapa saja pasangan pelanggan yang berasal dari kota/alamat yang sama?
-- Jalur ERD: pelanggan (p1) <-> pelanggan (p2) [Self Join]
-- Hasil yang diharapkan: 1 pasang pelanggan beralamat 'Metro, Lampung' (arep dan galeh Saputra).
-- --------------------------------------------------------------------
SELECT p1.id_pelanggan AS id_pelanggan_1,
       p1.nama_pelanggan AS pelanggan_1,
       p2.id_pelanggan AS id_pelanggan_2,
       p2.nama_pelanggan AS pelanggan_2,
       p1.alamat_pelanggan AS alamat_sama
FROM pelanggan p1
JOIN pelanggan p2
  ON p1.alamat_pelanggan = p2.alamat_pelanggan
 AND p1.id_pelanggan < p2.id_pelanggan;
