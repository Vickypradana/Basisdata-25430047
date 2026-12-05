-- Modul 13: Milestone Proyek 13 — View per Peran PinkTech
-- Nama     : Vicky Pradana (25430047)
-- Database : toko_daring_pinktech_47
-- Jalankan sebagai akun mhs_47

USE toko_daring_pinktech_47;

-- ============================================================
-- 1. Peran: Admin Toko (PB-01, PB-02, PB-03)
--    Berhak melihat data pribadi pelanggan (email, no_wa, alamat)
--    untuk keperluan konfirmasi pesanan & layanan pelanggan.
-- ============================================================
CREATE OR REPLACE VIEW v_admin_pelanggan AS
SELECT id_pelanggan, nama_pelanggan, email_pelanggan, no_wa_pelanggan, alamat_pelanggan
FROM pelanggan;

CREATE OR REPLACE VIEW v_admin_pesanan AS
SELECT ps.id_pesanan,
       ps.tanggal_pesanan,
       pl.nama_pelanggan,
       ps.total_pesanan,
       ps.status_pesanan,
       pb.metode_pembayaran,
       pb.status_pembayaran
FROM pesanan ps
JOIN pelanggan pl ON pl.id_pelanggan = ps.id_pelanggan
LEFT JOIN pembayaran pb ON pb.id_pesanan = ps.id_pesanan;

-- ============================================================
-- 2. Peran: Petugas Gudang (PB-04, KI-03)
--    Hanya melihat data pengiriman + nama/alamat kirim;
--    MENYEMBUNYIKAN email_pelanggan, no_wa_pelanggan, alamat_pelanggan,
--    harga_produk, dan data pembayaran.
-- ============================================================
CREATE OR REPLACE VIEW v_gudang_pengiriman AS
SELECT pg.id_pengiriman,
       ps.id_pesanan,
       pl.nama_pelanggan,
       ps.alamat_pengiriman,
       pg.ekspedisi_pengiriman,
       pg.no_resi_pengiriman,
       pg.status_pengiriman
FROM pengiriman pg
JOIN pesanan ps ON ps.id_pesanan = pg.id_pesanan
JOIN pelanggan pl ON pl.id_pelanggan = ps.id_pelanggan;

-- View dengan WITH CHECK OPTION: hanya produk dengan stok < 10 (KI-03)
CREATE OR REPLACE VIEW v_gudang_stok_menipis AS
SELECT kode_produk, nama_produk, stok_produk
FROM produk
WHERE stok_produk < 10
WITH CHECK OPTION;

-- ============================================================
-- 3. Peran: Manajer / Pemilik Toko (PB-05, KI-01)
--    Hanya melihat ringkasan omzet harian;
--    MENYEMBUNYIKAN seluruh data pribadi pelanggan dan rincian pesanan.
-- ============================================================
CREATE OR REPLACE VIEW v_manajer_omzet_harian AS
SELECT DATE(tanggal_pesanan) AS tanggal,
       COUNT(*) AS jumlah_pesanan,
       SUM(total_pesanan) AS total_omzet
FROM pesanan
WHERE status_pesanan <> 'dibatalkan'
GROUP BY DATE(tanggal_pesanan);

-- ============================================================
-- Uji WITH CHECK OPTION (jalankan sebagai mhs_47)
-- Harapan: ditolak dengan ERROR 1369 CHECK OPTION failed
-- ============================================================
-- UPDATE v_gudang_stok_menipis
-- SET stok_produk = 50
-- WHERE kode_produk = 'AKS-003';
