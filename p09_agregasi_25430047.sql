-- 5 Laporan Ringkasan Agregasi dengan MODE ONLY_FULL_GROUP_BY aktif


USE toko_daring_pinktech_47;

SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- --------------------------------------------------------------------
-- Laporan 01 (KI-01): Jumlah dan Nilai Penjualan Harian + Grand Total (WITH ROLLUP)
-- Pemetaan KI: KI-01 mengetahui jumlah dan nilai penjualan per hari
-- Hasil yang diharapkan: 5 kelompok tanggal (1-5 Okt 2026) yang tidak dibatalkan
-- beserta baris NULL sebagai grand total (27 pesanan).
-- --------------------------------------------------------------------
SELECT DATE(tanggal_pesanan) AS tanggal,
       COUNT(*) AS jumlah_pesanan,
       SUM(total_pesanan) AS total_omzet,
       ROUND(AVG(total_pesanan), 2) AS rata_per_pesanan
FROM pesanan
WHERE status_pesanan <> 'dibatalkan'
GROUP BY DATE(tanggal_pesanan) WITH ROLLUP;

-- --------------------------------------------------------------------
-- Laporan 02 (KI-02): Produk Terlaris dengan Total Terjual >= 8 Unit (HAVING)
-- Pemetaan KI: KI-02 mengetahui produk yang paling laris terjual
-- Hasil yang diharapkan: 5 produk paling laku (MON-001, LAP-001, AKS-001,
-- PC-001, AKS-003) urut dari kuantitas terbanyak; produk < 8 unit tersaring oleh HAVING.
-- --------------------------------------------------------------------
SELECT pr.kode_produk,
       pr.nama_produk,
       SUM(dp.jumlah_produk) AS total_terjual,
       SUM(dp.subtotal_detail) AS total_omzet_produk
FROM detail_pesanan dp
JOIN produk pr ON pr.kode_produk = dp.kode_produk
GROUP BY pr.kode_produk, pr.nama_produk
HAVING SUM(dp.jumlah_produk) >= 8
ORDER BY total_terjual DESC, total_omzet_produk DESC;

-- --------------------------------------------------------------------
-- Laporan 03 (KI-04): Metode Pembayaran yang Sering Digunakan (Berhasil)
-- Pemetaan KI: KI-04 mengetahui metode pembayaran yang sering digunakan pelanggan
-- Hasil yang diharapkan: 6 kelompok metode pembayaran (transfer_bank, OVO, DANA,
-- GoPay, kartu_kredit, COD) dengan total nominal, rata-rata, min, dan max.
-- --------------------------------------------------------------------
SELECT metode_pembayaran,
       COUNT(*) AS jumlah_transaksi,
       SUM(jumlah_pembayaran) AS total_pembayaran,
       ROUND(AVG(jumlah_pembayaran), 2) AS rata_pembayaran,
       MIN(jumlah_pembayaran) AS nominal_terkecil,
       MAX(jumlah_pembayaran) AS nominal_terbesar
FROM pembayaran
WHERE status_pembayaran = 'berhasil'
GROUP BY metode_pembayaran
ORDER BY total_pembayaran DESC;

-- --------------------------------------------------------------------
-- Laporan 04 (KI-05): Rekap Pengiriman per Ekspedisi dan Status (WITH ROLLUP)
-- Pemetaan KI: KI-05 mengetahui status pengiriman setiap pesanan
-- Hasil yang diharapkan: 6 kelompok ekspedisi x status (J&T dan JNE masing-masing
-- diproses, dikirim, diterima), ditambah baris subtotal per ekspedisi dan grand total (24).
-- --------------------------------------------------------------------
SELECT ekspedisi_pengiriman,
       status_pengiriman,
       COUNT(*) AS jumlah_paket
FROM pengiriman
GROUP BY ekspedisi_pengiriman, status_pengiriman WITH ROLLUP;

-- --------------------------------------------------------------------
-- Laporan 05 (KI-06): Pelanggan dengan Total Belanja > Rp50.000.000 (HAVING)
-- Pemetaan KI: KI-06 mengetahui pelanggan dengan jumlah pembelian terbesar
-- Hasil yang diharapkan: 3 pelanggan teratas (regina, nia Ramadhani, arep)
-- yang pesanan non-batalnya melebihi 50 juta; pelanggan di bawahnya tersaring HAVING.
-- --------------------------------------------------------------------
SELECT pl.id_pelanggan,
       pl.nama_pelanggan,
       COUNT(ps.id_pesanan) AS jumlah_pesanan,
       SUM(ps.total_pesanan) AS total_belanja,
       ROUND(AVG(ps.total_pesanan), 2) AS rata_belanja
FROM pelanggan pl
JOIN pesanan ps ON ps.id_pelanggan = pl.id_pelanggan
WHERE ps.status_pesanan <> 'dibatalkan'
GROUP BY pl.id_pelanggan, pl.nama_pelanggan
HAVING SUM(ps.total_pesanan) > 50000000
ORDER BY total_belanja DESC;
